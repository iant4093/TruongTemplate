//! Helper-process and file-write helpers shared by the desktop apps. Copy to
//! `src-tauri/src/process.rs` (or a core crate) and `mod process;`.
//!
//! Windows needs the `windows` crate with the features `Win32_Foundation`,
//! `Win32_System_JobObjects`, `Win32_System_Threading` and `Win32_UI_Shell`.
//!
//! Every fix here came from a real bug in one of the apps:
//! - helper tools left running after the app quit or crashed (kill-on-close job)
//! - long background work making games stutter (background priority, `fullscreen_app_running`)
//! - a stuck tool hanging a job forever, or flooding memory with output (`run_command_with_timeout`)
//! - half-written settings or index files after a crash, and renames failing while antivirus
//!   holds the file (`atomic_write_bytes`, `rename_with_windows_retry`)

use std::io::Read;
use std::path::Path;
use std::process::{Child, Command, Output, Stdio};
use std::time::{Duration, Instant};

/// Assigns `child` to an app-lifetime Windows Job Object configured with
/// `JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE`, so a helper tool the app started (ffmpeg, rclone, a
/// downloader) is ended by Windows when the app quits, crashes or is killed, instead of running
/// on in the background. Call it right after `spawn()`. A no-op elsewhere.
#[cfg(target_os = "windows")]
pub fn assign_to_kill_on_close_job(child: &Child) {
    use std::os::windows::io::AsRawHandle;
    assign_handle_to_kill_on_close_job(child.as_raw_handle());
}

/// Same as [`assign_to_kill_on_close_job`] for a process handle from elsewhere, such as a
/// `tokio::process::Child` (`child.raw_handle()`).
#[cfg(target_os = "windows")]
pub fn assign_handle_to_kill_on_close_job(process: std::os::windows::io::RawHandle) {
    use std::sync::OnceLock;
    use windows::core::PCWSTR;
    use windows::Win32::Foundation::HANDLE;
    use windows::Win32::System::JobObjects::{
        AssignProcessToJobObject, CreateJobObjectW, JobObjectExtendedLimitInformation,
        SetInformationJobObject, JOBOBJECT_EXTENDED_LIMIT_INFORMATION,
        JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE,
    };

    static JOB_HANDLE: OnceLock<isize> = OnceLock::new();
    let job_raw = *JOB_HANDLE.get_or_init(|| unsafe {
        let Ok(job) = CreateJobObjectW(None, PCWSTR::null()) else {
            return 0;
        };
        let mut info = JOBOBJECT_EXTENDED_LIMIT_INFORMATION::default();
        info.BasicLimitInformation.LimitFlags = JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE;
        let ok = SetInformationJobObject(
            job,
            JobObjectExtendedLimitInformation,
            &info as *const _ as *const core::ffi::c_void,
            std::mem::size_of::<JOBOBJECT_EXTENDED_LIMIT_INFORMATION>() as u32,
        );
        if ok.is_err() {
            return 0;
        }
        job.0 as isize
    });

    if job_raw != 0 {
        let job = HANDLE(job_raw as *mut core::ffi::c_void);
        let proc_handle = HANDLE(process);
        unsafe {
            let _ = AssignProcessToJobObject(job, proc_handle);
        }
    }
}

/// No-op on non-Windows platforms.
#[cfg(not(target_os = "windows"))]
pub fn assign_to_kill_on_close_job(_child: &Child) {}

thread_local! {
    static BACKGROUND_DEPTH: std::cell::Cell<u32> = const { std::cell::Cell::new(0) };
}

/// While alive, the calling thread runs at background priority: on Windows its CPU, disk and
/// memory priority all drop, so scans, indexing and other long jobs give way to games and whatever
/// else the user is doing, and helper tools it starts run below normal priority too. Nests; a no-op for the OS outside Windows.
#[must_use = "the thread goes back to normal priority when this is dropped"]
pub struct BackgroundPriority {
    #[cfg(target_os = "windows")]
    entered: bool,
    _not_send: std::marker::PhantomData<*const ()>,
}

/// Puts the calling thread at background priority until the returned guard drops.
pub fn background_priority() -> BackgroundPriority {
    BACKGROUND_DEPTH.with(|d| d.set(d.get() + 1));
    #[cfg(target_os = "windows")]
    {
        use windows::Win32::System::Threading::{
            GetCurrentThread, SetThreadPriority, THREAD_MODE_BACKGROUND_BEGIN,
        };
        // Fails when the thread is already in background mode (an outer guard): leave it to that one.
        let entered =
            unsafe { SetThreadPriority(GetCurrentThread(), THREAD_MODE_BACKGROUND_BEGIN) }.is_ok();
        BackgroundPriority {
            entered,
            _not_send: std::marker::PhantomData,
        }
    }
    #[cfg(not(target_os = "windows"))]
    {
        BackgroundPriority {
            _not_send: std::marker::PhantomData,
        }
    }
}

impl Drop for BackgroundPriority {
    fn drop(&mut self) {
        BACKGROUND_DEPTH.with(|d| d.set(d.get().saturating_sub(1)));
        #[cfg(target_os = "windows")]
        if self.entered {
            use windows::Win32::System::Threading::{
                GetCurrentThread, SetThreadPriority, THREAD_MODE_BACKGROUND_END,
            };
            unsafe {
                let _ = SetThreadPriority(GetCurrentThread(), THREAD_MODE_BACKGROUND_END);
            }
        }
    }
}

/// Keeps the calling thread at background priority for the rest of its life (for threads that
/// only ever do background work, such as worker pools).
pub fn make_current_thread_background() {
    std::mem::forget(background_priority());
}

/// Whether the calling thread is doing background work (inside [`background_priority`]).
pub fn current_thread_is_background() -> bool {
    BACKGROUND_DEPTH.with(|d| d.get() > 0)
}

/// Windows process-creation flags for a helper tool: no console window, and below-normal
/// priority when started from background work.
#[cfg(target_os = "windows")]
pub fn helper_creation_flags() -> u32 {
    const CREATE_NO_WINDOW: u32 = 0x0800_0000;
    const BELOW_NORMAL_PRIORITY_CLASS: u32 = 0x0000_4000;
    if current_thread_is_background() {
        CREATE_NO_WINDOW | BELOW_NORMAL_PRIORITY_CLASS
    } else {
        CREATE_NO_WINDOW
    }
}

/// Whether a full-screen game, video or presentation has the screen (Windows' own "busy"
/// state, the one it uses to hold back notifications). Always `false` elsewhere.
pub fn fullscreen_app_running() -> bool {
    #[cfg(target_os = "windows")]
    {
        use windows::Win32::UI::Shell::{
            SHQueryUserNotificationState, QUNS_BUSY, QUNS_PRESENTATION_MODE,
            QUNS_RUNNING_D3D_FULL_SCREEN,
        };
        match unsafe { SHQueryUserNotificationState() } {
            Ok(state) => {
                state == QUNS_BUSY
                    || state == QUNS_RUNNING_D3D_FULL_SCREEN
                    || state == QUNS_PRESENTATION_MODE
            }
            Err(_) => false,
        }
    }
    #[cfg(not(target_os = "windows"))]
    {
        false
    }
}

/// Spawns `cmd` with piped stdout/stderr, assigns it to the Windows kill-on-close Job Object,
/// drains pipes without deadlock, and terminates the child if it exceeds `timeout`.
pub fn run_command_with_timeout(cmd: &mut Command, timeout: Duration) -> std::io::Result<Output> {
    run_command_with_timeout_capped(cmd, timeout, DEFAULT_MAX_STDOUT_BYTES)
}

/// Default cap on captured stdout for [`run_command_with_timeout`].
pub const DEFAULT_MAX_STDOUT_BYTES: usize = 64 * 1024 * 1024;

/// Like [`run_command_with_timeout`], keeping at most `max_stdout_bytes` of stdout (for tools that
/// write whole full-resolution images to stdout).
pub fn run_command_with_timeout_capped(
    cmd: &mut Command,
    timeout: Duration,
    max_stdout_bytes: usize,
) -> std::io::Result<Output> {
    cmd.stdin(Stdio::null())
        .stdout(Stdio::piped())
        .stderr(Stdio::piped());

    let mut child = cmd.spawn()?;
    assign_to_kill_on_close_job(&child);

    let stdout_pipe = child.stdout.take();
    let stderr_pipe = child.stderr.take();

    fn read_capped<R: Read>(mut reader: R, max_bytes: usize) -> Vec<u8> {
        let mut buf = Vec::new();
        let mut chunk = [0u8; 8192];
        loop {
            match reader.read(&mut chunk) {
                Ok(0) | Err(_) => break,
                Ok(n) => {
                    let remaining = max_bytes.saturating_sub(buf.len());
                    if remaining > 0 {
                        buf.extend_from_slice(&chunk[..n.min(remaining)]);
                    }
                }
            }
        }
        buf
    }

    const MAX_STDERR_BYTES: usize = 16 * 1024 * 1024;

    let stdout_handle = std::thread::spawn(move || {
        stdout_pipe
            .map(|r| read_capped(r, max_stdout_bytes))
            .unwrap_or_default()
    });
    let stderr_handle = std::thread::spawn(move || {
        stderr_pipe
            .map(|r| read_capped(r, MAX_STDERR_BYTES))
            .unwrap_or_default()
    });

    let deadline = Instant::now() + timeout;
    let status = loop {
        match child.try_wait()? {
            Some(status) => break status,
            None => {
                if Instant::now() >= deadline {
                    let _ = child.kill();
                    let _ = child.wait();
                    let _ = stdout_handle.join();
                    let _ = stderr_handle.join();
                    return Err(std::io::Error::new(
                        std::io::ErrorKind::TimedOut,
                        format!("subprocess timed out after {}s", timeout.as_secs()),
                    ));
                }
                std::thread::sleep(Duration::from_millis(20));
            }
        }
    };

    let stdout = stdout_handle.join().unwrap_or_default();
    let stderr = stderr_handle.join().unwrap_or_default();
    Ok(Output {
        status,
        stdout,
        stderr,
    })
}

/// Atomically renames `from` to `to`, retrying briefly on Windows where antivirus scanners
/// or recently closed mmap/file handles can transiently hold `ERROR_SHARING_VIOLATION` / `AccessDenied`.
pub fn rename_with_windows_retry(from: &Path, to: &Path) -> std::io::Result<()> {
    let attempts = if cfg!(windows) { 5 } else { 1 };
    let mut last_err = None;
    for attempt in 0..attempts {
        match std::fs::rename(from, to) {
            Ok(()) => return Ok(()),
            Err(e) => {
                last_err = Some(e);
                if attempt + 1 < attempts {
                    std::thread::sleep(Duration::from_millis(50 * (attempt as u64 + 1)));
                }
            }
        }
    }
    Err(last_err.unwrap_or_else(|| {
        std::io::Error::other(format!(
            "rename {} -> {} failed",
            from.display(),
            to.display()
        ))
    }))
}

/// Atomically writes `bytes` to `dest` via a sibling temporary file and [`rename_with_windows_retry`].
pub fn atomic_write_bytes(dest: &Path, bytes: &[u8]) -> std::io::Result<()> {
    use std::io::Write;
    use std::sync::atomic::{AtomicU64, Ordering};

    static TMP_SEQ: AtomicU64 = AtomicU64::new(0);

    let parent = dest
        .parent()
        .ok_or_else(|| std::io::Error::other("missing parent directory"))?;
    std::fs::create_dir_all(parent)?;

    let pid = std::process::id();
    let seq = TMP_SEQ.fetch_add(1, Ordering::Relaxed);
    let file_name = dest.file_name().and_then(|n| n.to_str()).unwrap_or("file");
    let tmp_path = parent.join(format!(".{file_name}.tmp-{pid}-{seq}"));

    let write_res = (|| -> std::io::Result<()> {
        let mut f = std::fs::File::create(&tmp_path)?;
        f.write_all(bytes)?;
        f.flush()?;
        Ok(())
    })();
    if let Err(err) = write_res {
        let _ = std::fs::remove_file(&tmp_path);
        return Err(err);
    }

    if let Err(err) = rename_with_windows_retry(&tmp_path, dest) {
        let _ = std::fs::remove_file(&tmp_path);
        return Err(err);
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn background_priority_nests_and_restores() {
        assert!(!current_thread_is_background());
        {
            let _outer = background_priority();
            assert!(current_thread_is_background());
            {
                let _inner = background_priority();
                assert!(current_thread_is_background());
            }
            assert!(current_thread_is_background());
        }
        assert!(!current_thread_is_background());
    }

    #[test]
    fn atomic_write_replaces_the_file_and_leaves_no_temp_files() {
        let dir = std::env::temp_dir().join(format!("template-atomic-{}", std::process::id()));
        let dest = dir.join("settings.json");
        atomic_write_bytes(&dest, b"one").unwrap();
        atomic_write_bytes(&dest, b"two").unwrap();
        assert_eq!(std::fs::read(&dest).unwrap(), b"two");
        let leftovers = std::fs::read_dir(&dir).unwrap().count();
        let _ = std::fs::remove_dir_all(&dir);
        assert_eq!(leftovers, 1);
    }
}
