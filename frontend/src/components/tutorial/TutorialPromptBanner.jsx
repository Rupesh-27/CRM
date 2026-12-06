import React, { useState } from 'react';
import { useTutorial } from '../../context/TutorialContext';
import { PlayCircle, Sparkles, X } from 'lucide-react';

export const TutorialPromptBanner = ({ type = 'employee' }) => {
  const storageKey = `inzovate_tour_banner_dismissed_${type}`;
  const [dismissed, setDismissed] = useState(
    () => sessionStorage.getItem(storageKey) === '1'
  );
  const { openTutorial } = useTutorial();

  if (dismissed) return null;

  const handleDismiss = () => {
    sessionStorage.setItem(storageKey, '1');
    setDismissed(true);
  };

  const handleStart = () => {
    openTutorial(type);
  };

  const isCustomer = type === 'customer';

  return (
    <div className="relative bg-gradient-to-r from-sky-50 via-white to-indigo-50 border border-sky-200/90 rounded-2xl p-4 sm:p-5 shadow-sm flex flex-col sm:flex-row sm:items-center justify-between gap-3 sm:gap-4">
      <div className="flex items-start sm:items-center gap-3 pr-8 sm:pr-0 min-w-0">
        <div className="p-2 sm:p-2.5 rounded-xl bg-sky-100 text-sky-600 flex-shrink-0">
          <Sparkles className="w-4 h-4 sm:w-5 sm:h-5" />
        </div>
        <div className="min-w-0">
          <div className="text-xs sm:text-sm font-bold text-slate-900">
            {isCustomer
              ? 'New to the Customer Portal? Check out the interactive Tutorial!'
              : 'New to Inzovate CRM? Check out the step-by-step Tutorial!'}
          </div>
          <p className="text-xs text-slate-600 mt-0.5 leading-relaxed">
            {isCustomer
              ? 'Take a quick guided tour of enquiries, live project milestones, and profile settings (also available anytime in the top bar).'
              : 'Watch an automated mock walkthrough of leads, follow-ups, deals, projects, and reports (also available anytime in the top bar).'}
          </p>
        </div>
      </div>

      <div className="flex items-center gap-2 sm:flex-shrink-0">
        <button
          type="button"
          onClick={handleStart}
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
