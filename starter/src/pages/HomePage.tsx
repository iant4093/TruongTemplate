import React from 'react';
import { Sparkles } from 'lucide-react';
import { EmptyState, ViewHeader } from '../components/ui';

export const HomePage: React.FC = () => (
  <div className="view">
    <ViewHeader title="Home" subtitle="{{DESCRIPTION}}" />
    <EmptyState
      icon={<Sparkles size={28} strokeWidth={1.4} />}
      title="Nothing here yet"
      description="This is where {{APP_NAME}} starts. Add its first page here."
    />
  </div>
);
