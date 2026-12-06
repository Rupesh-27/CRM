import React from 'react';
import { Outlet, NavLink } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';
import { useTutorial } from '../context/TutorialContext';
import { LogOut, LayoutDashboard, User, MessageSquare, FolderGit2, PlayCircle } from 'lucide-react';

export const CustomerLayout = () => {
  const { user, logout } = useAuth();
  const { openTutorial } = useTutorial();

  const links = [
    { to: '/customer/dashboard', label: 'Dashboard', icon: LayoutDashboard },
    { to: '/customer/profile', label: 'My Profile', icon: User },
    { to: '/customer/enquiries', label: 'My Enquiries', icon: MessageSquare },
    { to: '/customer/projects', label: 'My Projects', icon: FolderGit2 },
  ];

  return (
    <div className="min-h-screen bg-slate-50 flex flex-col">
      {/* Top Header */}
      <header className="bg-white border-b border-slate-200 sticky top-0 z-30 shadow-sm">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="flex justify-between h-16 items-center">
            <div className="flex items-center gap-3">
              <div className="flex items-center gap-2.5">
                <img src="/logo.jpg" alt="Inzovate Technologies" className="w-9 h-9 rounded-xl shadow-sm object-cover border border-slate-200" />
                <span className="font-extrabold text-transparent bg-clip-text bg-gradient-to-r from-sky-600 via-sky-700 to-blue-700 text-base tracking-tight">INZOVATE</span>
              </div>
              <span className="text-xs font-semibold uppercase tracking-wider text-slate-400 border-l border-slate-200 pl-3 hidden sm:inline">
                Customer Portal
              </span>
            </div>

            <div className="flex items-center gap-2 sm:gap-4">
              <button
                type="button"
                onClick={() => openTutorial('customer')}
                title="Watch Customer Portal Tutorial"
                className="inline-flex items-center gap-1.5 px-2.5 py-1.5 rounded-lg bg-sky-50 hover:bg-sky-100 text-sky-700 border border-sky-200 text-xs font-semibold transition"
              >
                <PlayCircle className="w-4 h-4 text-sky-600" />
                <span className="hidden sm:inline">Tutorial</span>
              </button>
              <div className="text-right hidden sm:block">
                <div className="text-sm font-semibold text-slate-800">{user?.fullName}</div>
                <div className="text-xs text-slate-500">{user?.email}</div>
              </div>
              <button
                onClick={logout}
                className="flex items-center gap-1.5 px-3 py-1.5 text-xs font-semibold text-slate-600 hover:text-rose-600 hover:bg-rose-50 rounded-lg transition"
              >
                <LogOut className="w-4 h-4" />
                <span>Sign out</span>
              </button>
            </div>
          </div>
        </div>

        {/* Navigation Tabs */}
        <div className="border-t border-slate-100 bg-slate-50/50 overflow-x-auto">
          <div className="max-w-7xl mx-auto px-3 sm:px-6 lg:px-8 flex gap-1 sm:gap-2 min-w-max">
            {links.map((link) => {
              const Icon = link.icon;
              return (
                <NavLink
                  key={link.to}
                  to={link.to}
                  className={({ isActive }) =>
                    `flex items-center gap-2 py-3 px-3 sm:px-3.5 border-b-2 text-xs sm:text-sm font-medium whitespace-nowrap flex-shrink-0 transition ${
                      isActive
                        ? 'border-sky-600 text-sky-600 bg-sky-50/70 font-semibold shadow-sm'
                        : 'border-transparent text-slate-600 hover:text-slate-900 hover:border-slate-300'
                    }`
                  }
                >
                  <Icon className="w-4 h-4 flex-shrink-0" />
                  <span>{link.label}</span>
                </NavLink>
              );
            })}
          </div>
        </div>
      </header>

      {/* Main Container */}
      <main className="flex-1 max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-5 sm:py-8 w-full min-w-0">
        <Outlet />
      </main>

      {/* Footer */}
      <footer className="bg-white border-t border-slate-200 py-6 text-center text-xs text-slate-500">
        <p>&copy; {new Date().getFullYear()} Inzovate Technologies Inc. All customer records are confidential and encrypted.</p>
      </footer>
    </div>
  );
};
