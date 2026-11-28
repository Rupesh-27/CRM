import React from 'react';
import { useAuth } from '../context/AuthContext';
import { LogOut, User as UserIcon, Building2 } from 'lucide-react';

export const Navbar = () => {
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
    <header className="h-16 bg-white border-b border-slate-200 px-6 flex items-center justify-between sticky top-0 z-30 shadow-sm">
      <div className="flex items-center gap-3">
        <div className="flex items-center gap-2.5">
          <img src="/logo.jpg" alt="Inzovate Technologies" className="w-9 h-9 rounded-xl shadow-sm object-cover border border-slate-200" />
          <span className="font-extrabold text-transparent bg-clip-text bg-gradient-to-r from-sky-600 via-sky-700 to-blue-700 text-base tracking-tight">INZOVATE</span>
        </div>
        <span className="text-xs font-semibold uppercase tracking-wider text-slate-400 border-l border-slate-200 pl-3 hidden sm:inline">
          Inzovate Technologies CRM
        </span>
      </div>

      <div className="flex items-center gap-4">
        <div className="flex items-center gap-3 text-right">
          <div>
            <div className="text-sm font-semibold text-slate-800">{user?.fullName}</div>
            <div className="text-xs text-indigo-600 font-medium">{getRoleLabel(user?.role)}</div>
          </div>
          <div className="w-9 h-9 rounded-full bg-indigo-100 text-indigo-700 font-bold flex items-center justify-center text-sm border border-indigo-200">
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
