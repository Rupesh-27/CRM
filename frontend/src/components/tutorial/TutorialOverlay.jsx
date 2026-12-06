import React, { useState, useEffect, useRef, useCallback } from 'react';
import { useTutorial } from '../../context/TutorialContext';
import { TUTORIAL_CONFIG } from '../../data/tutorialSteps';
import { MockCRMView } from './MockCRMView';
import { ChevronLeft, ChevronRight, Volume2, VolumeX, X } from 'lucide-react';

export const TutorialOverlay = () => {
  const { isOpen, tutorialType, closeTutorial } = useTutorial();
  const tour = TUTORIAL_CONFIG[tutorialType] || TUTORIAL_CONFIG.admin;
  const steps = tour.steps;

  const [stepIndex, setStepIndex] = useState(0);
  const [voiceEnabled, setVoiceEnabled] = useState(true);
  const [targetRect, setTargetRect] = useState(null);
  const [placePopupTop, setPlacePopupTop] = useState(false);

  const containerRef = useRef(null);
  const timerRef = useRef(null);
  const rafRef = useRef(null);

  const currentStep = steps[stepIndex] || steps[0];

  const stopSpeechAndTimers = useCallback(() => {
    if (timerRef.current) {
      clearTimeout(timerRef.current);
      timerRef.current = null;
    }
    if (typeof window !== 'undefined' && 'speechSynthesis' in window) {
      try {
        window.speechSynthesis.cancel();
      } catch (e) {
        // ignore
      }
    }
  }, []);

  // Reset to step 0 when opening tutorial
  useEffect(() => {
    if (isOpen) {
      setStepIndex(0);
      setTargetRect(null);
    } else {
      stopSpeechAndTimers();
    }
  }, [isOpen, tutorialType, stopSpeechAndTimers]);

  // Measure target bounding box cleanly using requestAnimationFrame (no layout thrashing)
  const updateTargetPosition = useCallback(() => {
    if (!isOpen || !containerRef.current || !currentStep) return;
    if (rafRef.current) cancelAnimationFrame(rafRef.current);

    rafRef.current = requestAnimationFrame(() => {
      const targetEl = containerRef.current?.querySelector(`[data-tour-id="${currentStep.targetId}"]`);
      if (!targetEl) {
        setTargetRect(null);
        return;
      }
      const rect = targetEl.getBoundingClientRect();
      const pad = 8;
      const clampedTop = Math.max(64, rect.top - pad);
      const clampedLeft = Math.max(8, rect.left - pad);
      const clampedWidth = Math.min(window.innerWidth - clampedLeft - 8, rect.width + pad * 2);
      const clampedHeight = Math.min(window.innerHeight - clampedTop - 8, rect.height + pad * 2);

      setTargetRect({
        top: clampedTop,
        left: clampedLeft,
        width: Math.max(40, clampedWidth),
        height: Math.max(36, clampedHeight)
      });

      const targetCenterY = rect.top + rect.height / 2;
      setPlacePopupTop(targetCenterY > window.innerHeight * 0.5);
    });
  }, [isOpen, currentStep]);

  // Scroll target element into view on step change & re-measure cleanly
  useEffect(() => {
    if (!isOpen || !currentStep) return;

    const initialMeasure = setTimeout(() => {
      const targetEl = containerRef.current?.querySelector(`[data-tour-id="${currentStep.targetId}"]`);
      if (targetEl) {
        targetEl.scrollIntoView({ behavior: 'smooth', block: 'center' });
      }
      updateTargetPosition();
    }, 60);

    const settledMeasure = setTimeout(updateTargetPosition, 380);

    window.addEventListener('resize', updateTargetPosition);
    const scroller = containerRef.current;
    scroller?.addEventListener('scroll', updateTargetPosition, { passive: true });

    return () => {
      clearTimeout(initialMeasure);
      clearTimeout(settledMeasure);
      if (rafRef.current) cancelAnimationFrame(rafRef.current);
      window.removeEventListener('resize', updateTargetPosition);
      scroller?.removeEventListener('scroll', updateTargetPosition);
    };
  }, [isOpen, stepIndex, currentStep, updateTargetPosition]);

  // Advance helper
  const advanceStep = useCallback(() => {
    setStepIndex((prev) => {
      if (prev + 1 < steps.length) {
        return prev + 1;
      }
      closeTutorial();
      return 0;
    });
  }, [steps.length, closeTutorial]);

  // Voice narration + non-hanging auto-advance timer
  useEffect(() => {
    if (!isOpen || !currentStep) return;

    stopSpeechAndTimers();
    let advanced = false;

    const triggerAdvance = (delayMs) => {
      if (advanced) return;
      if (timerRef.current) clearTimeout(timerRef.current);
      timerRef.current = setTimeout(() => {
        if (!advanced) {
          advanced = true;
          advanceStep();
        }
      }, delayMs);
    };

    const wordCount = (currentStep.voiceText || currentStep.description).split(/\s+/).length;
    // Hard safety timeout guarantees tutorial NEVER hangs even if SpeechSynthesis fails on any device
    const safetyTimeoutMs = Math.max(5200, wordCount * 430 + 2500);

    if (voiceEnabled && typeof window !== 'undefined' && 'speechSynthesis' in window) {
      try {
        const utterance = new SpeechSynthesisUtterance(currentStep.voiceText || currentStep.description);
        utterance.lang = 'en-US';
        utterance.rate = 1.0;
        utterance.pitch = 1.0;

        utterance.onend = () => triggerAdvance(950);
        utterance.onerror = () => triggerAdvance(2500);

        // Fallback in case browser drops onend event
        timerRef.current = setTimeout(() => {
          if (!advanced) {
            advanced = true;
            advanceStep();
          }
        }, safetyTimeoutMs);

        window.speechSynthesis.speak(utterance);
      } catch (e) {
        triggerAdvance(4500);
      }
    } else {
      triggerAdvance(4500);
    }

    return () => {
      advanced = true;
      stopSpeechAndTimers();
    };
  }, [isOpen, stepIndex, voiceEnabled, currentStep, advanceStep, stopSpeechAndTimers]);

  // Allow Escape key to exit immediately
  useEffect(() => {
    if (!isOpen) return;
    const handleEsc = (e) => {
      if (e.key === 'Escape') closeTutorial();
    };
    window.addEventListener('keydown', handleEsc);
    return () => window.removeEventListener('keydown', handleEsc);
  }, [isOpen, closeTutorial]);

  if (!isOpen) return null;

  const progressPct = Math.round(((stepIndex + 1) / steps.length) * 100);

  return (
    <div className="fixed inset-0 z-50 bg-slate-900 overflow-hidden">
      {/* Fixed Top Control Bar (ONLY interactive bar) */}
      <div className="fixed top-0 inset-x-0 z-[70] bg-slate-900/95 backdrop-blur-md border-b border-slate-800 text-white shadow-lg">
        <div className="max-w-7xl mx-auto px-3 sm:px-6 h-14 flex items-center justify-between gap-2">
          <div className="flex items-center gap-2 min-w-0">
            <span className="px-2 py-0.5 rounded-md bg-sky-500/20 text-sky-300 border border-sky-400/30 text-[11px] font-bold uppercase tracking-wider hidden sm:inline">
              {tour.label}
            </span>
            <span className="text-xs sm:text-sm font-semibold text-slate-200 whitespace-nowrap">
              Step {stepIndex + 1} / {steps.length}
            </span>
          </div>

          <div className="flex items-center gap-1.5 sm:gap-2">
            {/* Voice Mute / Unmute Icon */}
            <button
              type="button"
              onClick={() => setVoiceEnabled((prev) => !prev)}
              aria-label={voiceEnabled ? 'Mute voice narration' : 'Unmute voice narration'}
              title={voiceEnabled ? 'Mute voice' : 'Enable voice'}
              className={`p-2 rounded-lg transition ${
                voiceEnabled ? 'bg-sky-500/20 text-sky-300 hover:bg-sky-500/30' : 'bg-slate-800 text-slate-400 hover:bg-slate-700'
              }`}
            >
              {voiceEnabled ? <Volume2 className="w-4 h-4" /> : <VolumeX className="w-4 h-4" />}
            </button>

            {/* Exit Tutorial */}
            <button
              type="button"
              onClick={closeTutorial}
              className="ml-1 inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg bg-rose-600 hover:bg-rose-500 text-white text-xs font-semibold shadow-sm transition whitespace-nowrap"
            >
              <X className="w-3.5 h-3.5" />
              <span>Exit Tutorial</span>
            </button>
          </div>
        </div>
        {/* Progress bar */}
        <div className="h-1 bg-slate-800 w-full">
          <div
            className="h-full bg-gradient-to-r from-sky-400 to-blue-500 transition-all duration-300"
            style={{ width: `${progressPct}%` }}
          />
        </div>
      </div>

      {/* Simulated Mock CRM Scroll Container (Strictly Locked Read-Only) */}
      <div
        ref={containerRef}
        className="h-full w-full pt-14 overflow-y-auto overflow-x-hidden pointer-events-none select-none bg-slate-50"
      >
        <MockCRMView screen={currentStep.screen} tutorialType={tutorialType} />
      </div>

      {/* Hard Click-Blocking Shield over Mock Area */}
      <div className="fixed inset-0 top-14 z-[60] pointer-events-auto cursor-not-allowed bg-transparent" />

      {/* Spotlight Highlight Box (Dimmed backdrop via box-shadow around target) */}
      {targetRect && (
        <div
          className="fixed z-[62] pointer-events-none rounded-2xl border-2 border-white ring-4 ring-sky-400/80 transition-all duration-300 ease-out"
          style={{
            top: targetRect.top,
            left: targetRect.left,
            width: targetRect.width,
            height: targetRect.height,
            boxShadow: '0 0 0 9999px rgba(15, 23, 42, 0.56)'
          }}
        />
      )}

      {/* Separate Floating Explanation Popup */}
      <div
        className={`fixed left-1/2 -translate-x-1/2 z-[68] w-[calc(100%-1.5rem)] max-w-md pointer-events-auto transition-all duration-300 ${
          placePopupTop ? 'top-[70px]' : 'bottom-4 sm:bottom-6'
        }`}
      >
        <div className="bg-white rounded-2xl shadow-2xl border border-slate-200 p-4 sm:p-5">
          <div className="flex items-center justify-between gap-2 mb-2">
            <span className="px-2.5 py-0.5 rounded-full bg-sky-50 text-sky-700 border border-sky-200 text-[11px] font-bold uppercase tracking-wider">
              {currentStep.role}
            </span>
            <span className="inline-flex items-center gap-1 text-[11px] font-medium text-slate-500">
              {voiceEnabled ? (
                <>
                  <Volume2 className="w-3.5 h-3.5 text-sky-600" />
                  <span>Voice Active</span>
                </>
              ) : (
                <span>Auto-playing</span>
              )}
            </span>
          </div>
          <h3 className="text-sm sm:text-base font-bold text-slate-900">{currentStep.title}</h3>
          <p className="mt-1 text-xs sm:text-sm text-slate-600 leading-relaxed">
            {currentStep.description}
          </p>

          {/* Visible Previous & Next Icon Controls inside Popup */}
          <div className="mt-3.5 pt-3 border-t border-slate-100 flex items-center justify-between">
            <span className="text-xs font-semibold text-slate-400">
              Step {stepIndex + 1} of {steps.length}
            </span>
            <div className="flex items-center gap-2">
              <button
                type="button"
                onClick={() => setStepIndex((prev) => Math.max(0, prev - 1))}
                disabled={stepIndex === 0}
                aria-label="Previous step"
                title="Previous step"
                className="p-2 rounded-xl bg-slate-100 hover:bg-slate-200 text-slate-700 border border-slate-200 disabled:opacity-40 disabled:cursor-not-allowed transition"
              >
                <ChevronLeft className="w-4 h-4" />
              </button>
              <button
                type="button"
                onClick={() => {
                  if (stepIndex + 1 < steps.length) {
                    setStepIndex(stepIndex + 1);
                  } else {
                    closeTutorial();
                  }
                }}
                aria-label="Next step"
                title="Next step"
                className="p-2 rounded-xl bg-sky-600 hover:bg-sky-500 text-white shadow-sm transition"
              >
                <ChevronRight className="w-4 h-4" />
              </button>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
};
