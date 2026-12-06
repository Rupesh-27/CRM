import React, { useState, useEffect, useRef } from 'react';
import { Link } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';
import { useTutorial } from '../context/TutorialContext';
import { getTutorialRoleType } from '../data/tutorialSteps';
import { ChangePasswordModal } from './ChangePasswordModal';
import { LogOut, Menu, X, Mail, Shield, LayoutDashboard, ChevronDown, KeyRound, PlayCircle } from 'lucide-react';

export const Navbar = ({ onToggleSidebar, isSidebarOpen }) => {
  const { user, logout } = useAuth();
  const { openTutorial } = useTutorial();
  const [profileOpen, setProfileOpen] = useState(false);
  const [changePwdOpen, setChangePwdOpen] = useState(false);
  const dropdownRef = useRef(null);

  const getRoleLabel = (role) => {
    switch (role) {
      case 'ROLE_ADMIN': return 'Administrator';
      case 'ROLE_MANAGER': return 'Sales Manager';
      case 'ROLE_SALES_EXECUTIVE': return 'Sales Executive';
      case 'ROLE_CUSTOMER': return 'Customer';
      default: return role;
    }
  };

  useEffect(() => {
    const handleClickOutside = (event) => {
      if (dropdownRef.current && !dropdownRef.current.contains(event.target)) {
        setProfileOpen(false);
      }
    };
    const handleKeyDown = (event) => {
      if (event.key === 'Escape') {
        setProfileOpen(false);
      }
    };

    if (profileOpen) {
      document.addEventListener('mousedown', handleClickOutside);
      window.addEventListener('keydown', handleKeyDown);
    }
    return () => {
      document.removeEventListener('mousedown', handleClickOutside);
      window.removeEventListener('keydown', handleKeyDown);
    };
  }, [profileOpen]);

  return (
    <header className="h-16 bg-white border-b border-slate-200 px-3 sm:px-6 flex items-center justify-between sticky top-0 z-30 shadow-sm">
      <div className="flex items-center gap-2 sm:gap-3 min-w-0">
        {onToggleSidebar && (
          <button
            type="button"
            onClick={onToggleSidebar}
            aria-label={isSidebarOpen ? 'Close navigation menu' : 'Open navigation menu'}
            className="lg:hidden p-2 -ml-1 text-slate-600 hover:text-slate-900 hover:bg-slate-100 rounded-lg transition"
          >
            {isSidebarOpen ? <X className="w-5 h-5" /> : <Menu className="w-5 h-5" />}
          </button>
        )}

        <div className="flex items-center gap-2 sm:gap-2.5">
          <img src="/logo.jpg" alt="Inzovate Technologies" className="w-8 h-8 sm:w-9 sm:h-9 rounded-xl shadow-sm object-cover border border-slate-200 flex-shrink-0" />
          <span className="font-extrabold text-transparent bg-clip-text bg-gradient-to-r from-sky-600 via-sky-700 to-blue-700 text-sm sm:text-base tracking-tight">
            INZOVATE
          </span>
        </div>
        <span className="text-xs font-semibold uppercase tracking-wider text-slate-400 border-l border-slate-200 pl-3 hidden md:inline">
          Inzovate Technologies CRM
        </span>
      </div>

      <div className="flex items-center gap-2 sm:gap-4 flex-shrink-0">
        {/* Quick Tutorial Trigger */}
        <button
          type="button"
          onClick={() => openTutorial(getTutorialRoleType(user?.role))}
          title="Watch Role Tutorial"
          className="inline-flex items-center gap-1.5 px-2.5 py-1.5 rounded-lg bg-sky-50 hover:bg-sky-100 text-sky-700 border border-sky-200 text-xs font-semibold transition"
        >
          <PlayCircle className="w-4 h-4 text-sky-600" />
          <span className="hidden sm:inline">Tutorial</span>
        </button>

        {/* Clickable Profile Trigger & Dropdown */}
        <div className="relative" ref={dropdownRef}>
          <button
            type="button"
            onClick={() => setProfileOpen((prev) => !prev)}
            aria-expanded={profileOpen}
            aria-haspopup="menu"
            aria-label="Open profile menu"
            className="flex items-center gap-2.5 sm:gap-3 text-right rounded-xl p-1 sm:px-2 sm:py-1 hover:bg-slate-50 focus:outline-none focus:ring-2 focus:ring-sky-500/40 transition"
          >
            <div className="hidden sm:block">
              <div className="text-sm font-semibold text-slate-800">{user?.fullName}</div>
              <div className="text-xs text-indigo-600 font-medium">{getRoleLabel(user?.role)}</div>
            </div>
            <div className="w-8 h-8 sm:w-9 sm:h-9 rounded-full bg-indigo-100 text-indigo-700 font-bold flex items-center justify-center text-sm border border-indigo-200 flex-shrink-0">
              {user?.fullName?.charAt(0) || 'U'}
            </div>
            <ChevronDown className={`w-4 h-4 text-slate-400 hidden sm:block transition-transform duration-150 ${profileOpen ? 'rotate-180' : ''}`} />
          </button>

          {profileOpen && (
            <div
              role="menu"
              className="absolute right-0 mt-2 w-64 bg-white rounded-2xl shadow-xl border border-slate-200 py-2 z-50 text-left"
            >
              <div className="px-4 py-3 border-b border-slate-100">
                <div className="flex items-center gap-3">
                  <div className="w-10 h-10 rounded-full bg-indigo-100 text-indigo-700 font-bold flex items-center justify-center text-base border border-indigo-200 flex-shrink-0">
                    {user?.fullName?.charAt(0) || 'U'}
                  </div>
                  <div className="min-w-0">
                    <div className="text-sm font-bold text-slate-900 truncate">{user?.fullName || 'User'}</div>
                    <span className="inline-flex items-center gap-1 mt-0.5 px-2 py-0.5 rounded-full text-[11px] font-semibold bg-indigo-50 text-indigo-700 border border-indigo-100">
                      <Shield className="w-3 h-3" />
                      {getRoleLabel(user?.role)}
                    </span>
                  </div>
                </div>
                {user?.email && (
                  <div className="mt-2.5 flex items-center gap-1.5 text-xs text-slate-500 truncate">
                    <Mail className="w-3.5 h-3.5 text-slate-400 flex-shrink-0" />
                    <span className="truncate">{user.email}</span>
                  </div>
                )}
              </div>

              <div className="py-1">
                <Link
                  to="/dashboard"
                  onClick={() => setProfileOpen(false)}
                  role="menuitem"
                  className="flex items-center gap-2.5 px-4 py-2 text-sm text-slate-700 hover:bg-slate-50 hover:text-slate-900 transition"
                >
                  <LayoutDashboard className="w-4 h-4 text-slate-400" />
                  <span>Dashboard</span>
                </Link>
                <button
                  type="button"
                  onClick={() => {
                    setProfileOpen(false);
                    openTutorial(getTutorialRoleType(user?.role));
                  }}
                  role="menuitem"
                  className="w-full flex items-center gap-2.5 px-4 py-2 text-sm text-sky-700 hover:bg-sky-50 transition text-left"
                >
                  <PlayCircle className="w-4 h-4 text-sky-600" />
                  <span>App Tutorial</span>
                </button>
                <button
                  type="button"
                  onClick={() => {
                    setProfileOpen(false);
                    setChangePwdOpen(true);
                  }}
                  role="menuitem"
                  className="w-full flex items-center gap-2.5 px-4 py-2 text-sm text-slate-700 hover:bg-slate-50 hover:text-slate-900 transition text-left"
                >
                  <KeyRound className="w-4 h-4 text-slate-400" />
                  <span>Change Password</span>
                </button>
              </div>

              <div className="border-t border-slate-100 pt-1">
                <button
                  type="button"
                  onClick={() => {
                    setProfileOpen(false);
                    logout();
                  }}
                  role="menuitem"
                  className="w-full flex items-center gap-2.5 px-4 py-2 text-sm font-medium text-rose-600 hover:bg-rose-50 transition text-left"
                >
                  <LogOut className="w-4 h-4" />
                  <span>Sign out</span>
                </button>
              </div>
            </div>
          )}
        </div>

        <button
          type="button"
          onClick={logout}
          title="Sign out"
          className="p-2 text-slate-500 hover:text-rose-600 hover:bg-rose-50 rounded-lg transition"
        >
          <LogOut className="w-5 h-5" />
        </button>
      </div>

      <ChangePasswordModal
        isOpen={changePwdOpen}
        onClose={() => setChangePwdOpen(false)}
      />
    </header>
  );
};
