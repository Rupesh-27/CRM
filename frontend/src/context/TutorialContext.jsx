import React, { createContext, useContext, useState, useCallback } from 'react';

const TutorialContext = createContext(null);

const VALID_TOUR_TYPES = ['admin', 'manager', 'sales', 'customer'];

export const TutorialProvider = ({ children }) => {
  const [isOpen, setIsOpen] = useState(false);
  const [tutorialType, setTutorialType] = useState('admin');

  const openTutorial = useCallback((type = 'admin') => {
    const normalized = type === 'employee' ? 'admin' : type;
    setTutorialType(VALID_TOUR_TYPES.includes(normalized) ? normalized : 'admin');
    setIsOpen(true);
  }, []);

  const closeTutorial = useCallback(() => {
    if (typeof window !== 'undefined' && 'speechSynthesis' in window) {
      try {
        window.speechSynthesis.cancel();
      } catch (e) {
        // ignore speech cleanup errors
      }
    }
    setIsOpen(false);
  }, []);

  return (
    <TutorialContext.Provider value={{ isOpen, tutorialType, openTutorial, closeTutorial }}>
      {children}
    </TutorialContext.Provider>
  );
};

export const useTutorial = () => useContext(TutorialContext);
