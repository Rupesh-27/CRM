import React, { useState } from 'react';
import { useTutorial } from '../../context/TutorialContext';
import { PlayCircle, Sparkles, X } from 'lucide-react';

const BANNER_COPY = {
  admin: {
    title: 'New to Inzovate CRM? Check out your 12-Step Admin Tutorial!',
    subtitle:
      'Watch an automated mock walkthrough of organization KPIs, leads, deals, projects, PDF reports, and employee management (also available anytime in the top bar).'
  },
  manager: {
    title: 'New to Inzovate CRM? Check out your 10-Step Sales Manager Tutorial!',
    subtitle:
      'Watch a guided mock tour of team dashboards, lead assignment, project creation, milestones, and PDF reports (also available anytime in the top bar).'
  },
  sales: {
    title: 'New to Inzovate CRM? Check out your 8-Step Sales Executive Tutorial!',
    subtitle:
      'Watch a guided mock tour of assigned leads, status qualification, follow-ups, deal conversion, and project milestones (also available anytime in the top bar).'
  },
  customer: {
    title: 'New to the Customer Portal? Check out your 5-Step Tutorial!',
    subtitle:
      'Take a quick guided tour of enquiries, live project milestones, and profile settings (also available anytime in the top bar).'
  }
};

export const TutorialPromptBanner = ({ type = 'admin' }) => {
  const storageKey = `inzovate_tour_banner_dismissed_${type}`;
  const [dismissed, setDismissed] = useState(
    () => sessionStorage.getItem(storageKey) === '1'
  );
  const { openTutorial } = useTutorial();

  if (dismissed) return null;

  const copy = BANNER_COPY[type] || BANNER_COPY.admin;

  const handleDismiss = () => {
    sessionStorage.setItem(storageKey, '1');
    setDismissed(true);
  };

  return (
    <div className="relative bg-gradient-to-r from-sky-50 via-white to-indigo-50 border border-sky-200/90 rounded-2xl p-4 sm:p-5 shadow-sm flex flex-col sm:flex-row sm:items-center justify-between gap-3 sm:gap-4">
      <div className="flex items-start sm:items-center gap-3 pr-8 sm:pr-0 min-w-0">
        <div className="p-2 sm:p-2.5 rounded-xl bg-sky-100 text-sky-600 flex-shrink-0">
          <Sparkles className="w-4 h-4 sm:w-5 sm:h-5" />
        </div>
        <div className="min-w-0">
          <div className="text-xs sm:text-sm font-bold text-slate-900">{copy.title}</div>
          <p className="text-xs text-slate-600 mt-0.5 leading-relaxed">{copy.subtitle}</p>
        </div>
      </div>

      <div className="flex items-center gap-2 sm:flex-shrink-0">
        <button
          type="button"
          onClick={() => openTutorial(type)}
          className="w-full sm:w-auto inline-flex items-center justify-center gap-1.5 px-3.5 py-2 rounded-xl bg-gradient-to-r from-sky-500 to-blue-600 hover:from-sky-400 hover:to-blue-500 text-white text-xs font-semibold shadow-sm transition whitespace-nowrap"
        >
          <PlayCircle className="w-4 h-4" />
          <span>Start Tutorial</span>
        </button>

        <button
          type="button"
          onClick={handleDismiss}
          aria-label="Dismiss tutorial notice"
          title="Dismiss"
          className="absolute top-3 right-3 sm:static p-1.5 rounded-lg text-slate-400 hover:text-slate-700 hover:bg-slate-100 transition flex-shrink-0"
        >
          <X className="w-4 h-4" />
        </button>
      </div>
    </div>
  );
};
