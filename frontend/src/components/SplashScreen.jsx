import React, { useState, useEffect } from 'react';

const SPLASH_SEEN_KEY = 'inzovate_splash_seen';

export const SplashScreen = () => {
  const alreadySeen = sessionStorage.getItem(SPLASH_SEEN_KEY) === '1';
  const [visible, setVisible] = useState(!alreadySeen);
  const [fading, setFading] = useState(false);

  useEffect(() => {
    if (alreadySeen) return;

    const fadeTimer = setTimeout(() => {
      setFading(true);
    }, 1200);

    const hideTimer = setTimeout(() => {
      sessionStorage.setItem(SPLASH_SEEN_KEY, '1');
      setVisible(false);
    }, 1600);

    return () => {
      clearTimeout(fadeTimer);
      clearTimeout(hideTimer);
    };
  }, [alreadySeen]);

  if (!visible) return null;

  return (
    <div
      aria-hidden="true"
      className={`fixed inset-0 z-50 flex flex-col items-center justify-center bg-white bg-gradient-to-br from-white via-sky-50 to-white px-6 transition-opacity duration-300 ${
        fading ? 'opacity-0 pointer-events-none' : 'opacity-100'
      }`}
    >
      {/* Subtle ambient glow */}
      <div className="absolute w-72 h-72 sm:w-96 sm:h-96 rounded-full bg-sky-200/35 blur-3xl pointer-events-none" />

      <div className="relative flex flex-col items-center text-center">
        {/* Animated Logo Card */}
        <div className="animate-splash-logo p-3 bg-white rounded-3xl shadow-xl shadow-sky-200/70 border border-slate-200/80 mb-5">
          <img
            src="/logo.jpg"
            alt="Inzovate Technologies"
            className="w-16 h-16 sm:w-20 sm:h-20 rounded-2xl object-contain"
          />
        </div>

        {/* Animated Brand Text */}
        <div className="animate-splash-text">
          <h1 className="text-2xl sm:text-3xl font-extrabold tracking-tight text-slate-900">
            <span className="text-inzovate-gradient">INZOVATE</span>{' '}
            <span>TECHNOLOGIES</span>
          </h1>
          <p className="mt-1.5 text-xs sm:text-sm font-medium text-slate-500 tracking-wide">
            Enterprise CRM & Client Portal
          </p>
        </div>

        {/* Smooth Progress Line */}
        <div className="mt-7 w-40 sm:w-48 h-1 bg-slate-200/80 rounded-full overflow-hidden">
          <div className="h-full w-full bg-gradient-to-r from-sky-400 via-sky-600 to-blue-600 rounded-full animate-splash-bar" />
        </div>
      </div>
    </div>
  );
};
