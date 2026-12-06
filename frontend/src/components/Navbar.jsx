import React from 'react';
import { useAuth } from '../context/AuthContext';
import { LogOut, Menu, X } from 'lucide-react';

export const Navbar = ({ onToggleSidebar, isSidebarOpen }) => {
  const { user, logout } = useAuth();

  const getRoleLabel = (role) => {
    switch (role) {
      case 'ROLE_ADMIN': return 'Administrator';
      case 'ROLE_MANAGER': return 'Sales Manager';
      case 'ROLE_SALES_EXECUTIVE': return 'Sales Executive';
      case 'ROLE_CUSTOMER': return 'Customer';
      default: return role;
    }
  };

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
        <div className="flex items-center gap-2.5 sm:gap-3 text-right">
          <div className="hidden sm:block">
            <div className="text-sm font-semibold text-slate-800">{user?.fullName}</div>
            <div className="text-xs text-indigo-600 font-medium">{getRoleLabel(user?.role)}</div>
          </div>
          <div
            title={`${user?.fullName || 'User'} (${getRoleLabel(user?.role)})`}
            className="w-8 h-8 sm:w-9 sm:h-9 rounded-full bg-indigo-100 text-indigo-700 font-bold flex items-center justify-center text-sm border border-indigo-200 flex-shrink-0"
          >
            {user?.fullName?.charAt(0) || 'U'}
          </div>
        </div>

        <button
          onClick={logout}
          title="Sign out"
          className="p-2 text-slate-500 hover:text-rose-600 hover:bg-rose-50 rounded-lg transition"
        >
          <LogOut className="w-5 h-5" />
        </button>
      </div>
    </header>
  );
};
