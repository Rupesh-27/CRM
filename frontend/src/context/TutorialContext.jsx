import React, { createContext, useContext, useState, useCallback } from 'react';

const TutorialContext = createContext(null);

export const TutorialProvider = ({ children }) => {
  const [isOpen, setIsOpen] = useState(false);
  const [tutorialType, setTutorialType] = useState('employee'); // 'employee' | 'customer'

  const openTutorial = useCallback((type = 'employee') => {
    setTutorialType(type === 'customer' ? 'customer' : 'employee');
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
