import React from 'react';

const colorMap = {
  // Lead statuses
  NEW: 'bg-blue-100 text-blue-800 border-blue-200',
  CONTACTED: 'bg-amber-100 text-amber-800 border-amber-200',
  INTERESTED: 'bg-purple-100 text-purple-800 border-purple-200',
  CONVERTED: 'bg-emerald-100 text-emerald-800 border-emerald-200',
  LOST: 'bg-rose-100 text-rose-800 border-rose-200',
  
  // Follow-up statuses
  PENDING: 'bg-amber-100 text-amber-800 border-amber-200',
  COMPLETED: 'bg-emerald-100 text-emerald-800 border-emerald-200',
  CANCELLED: 'bg-slate-100 text-slate-800 border-slate-200',

  // Deal statuses
  OPEN: 'bg-sky-100 text-sky-800 border-sky-200',
  WON: 'bg-emerald-100 text-emerald-800 border-emerald-200',

  // Project statuses
  NOT_STARTED: 'bg-slate-100 text-slate-800 border-slate-200',
  IN_PROGRESS: 'bg-blue-100 text-blue-800 border-blue-200',
  UNDER_REVIEW: 'bg-amber-100 text-amber-800 border-amber-200',
  ON_HOLD: 'bg-rose-100 text-rose-800 border-rose-200',

  // Customer statuses
  ACTIVE: 'bg-emerald-100 text-emerald-800 border-emerald-200',
  INACTIVE: 'bg-slate-100 text-slate-600 border-slate-200',
};

export const StatusBadge = ({ status }) => {
  if (!status) return null;
  const classes = colorMap[status] || 'bg-slate-100 text-slate-800 border-slate-200';
  const label = status.replace(/_/g, ' ');

  return (
    <span className={`inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-semibold border ${classes}`}>
      {label}
    </span>
  );
};
