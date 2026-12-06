import React from 'react';
import { NavLink } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';
import {
  LayoutDashboard,
  Users,
  Target,
  CalendarCheck,
  BadgeDollarSign,
  FolderGit2,
  BarChart3,
  UserCog,
  X,
} from 'lucide-react';

export const Sidebar = ({ isOpen = false, onClose }) => {
  const { isAdmin, isManager } = useAuth();

  const links = [
    { to: '/dashboard', label: 'Dashboard', icon: LayoutDashboard },
    { to: '/customers', label: 'Customers', icon: Users },
    { to: '/leads', label: 'Leads & Enquiries', icon: Target },
    { to: '/followups', label: 'Follow-ups', icon: CalendarCheck },
    { to: '/deals', label: 'Deals & Sales', icon: BadgeDollarSign },
    { to: '/projects', label: 'Customer Projects', icon: FolderGit2 },
  ];

  if (isAdmin || isManager) {
    links.push({ to: '/reports', label: 'Reports & Analytics', icon: BarChart3 });
  }

  if (isAdmin) {
    links.push({ to: '/employees', label: 'Employee Management', icon: UserCog });
  }

  const handleLinkClick = () => {
    if (onClose) onClose();
  };

  return (
    <>
      {/* Mobile Backdrop */}
      {isOpen && (
        <div
          className="fixed inset-0 bg-slate-900/50 backdrop-blur-sm z-30 lg:hidden"
          onClick={onClose}
          aria-hidden="true"
        />
      )}

      {/* Responsive Sidebar / Drawer */}
      <aside
        className={`fixed inset-y-0 left-0 z-40 w-64 bg-slate-900 text-slate-300 flex flex-col justify-between p-4 flex-shrink-0 transform transition-transform duration-200 ease-in-out lg:static lg:translate-x-0 lg:min-h-[calc(100vh-4rem)] lg:z-auto ${
          isOpen ? 'translate-x-0 shadow-2xl' : '-translate-x-full'
        }`}
      >
        <div className="space-y-1 overflow-y-auto">
          {/* Mobile Drawer Header */}
          <div className="flex items-center justify-between pb-3 mb-2 border-b border-slate-800 lg:hidden">
            <div className="flex items-center gap-2">
              <img src="/logo.jpg" alt="Inzovate Technologies" className="w-7 h-7 rounded-lg object-cover border border-slate-700" />
              <span className="font-bold text-white text-sm tracking-tight">INZOVATE CRM</span>
            </div>
            <button
              type="button"
              onClick={onClose}
              aria-label="Close navigation menu"
              className="p-1.5 text-slate-400 hover:text-white hover:bg-slate-800 rounded-lg transition"
            >
              <X className="w-4 h-4" />
            </button>
          </div>

          <div className="px-3 py-2 text-xs font-semibold uppercase tracking-wider text-slate-500">
            Navigation
          </div>
          {links.map((link) => {
            const Icon = link.icon;
            return (
              <NavLink
                key={link.to}
                to={link.to}
                onClick={handleLinkClick}
                className={({ isActive }) =>
                  `flex items-center gap-3 px-3.5 py-2.5 rounded-xl text-sm font-medium transition ${
                    isActive
                      ? 'bg-gradient-to-r from-sky-500 via-sky-600 to-blue-600 text-white shadow-md shadow-sky-500/25 font-semibold'
                      : 'text-slate-400 hover:bg-slate-800/80 hover:text-slate-200'
                  }`
                }
              >
                <Icon className="w-4 h-4 flex-shrink-0" />
                <span>{link.label}</span>
              </NavLink>
            );
          })}
        </div>

        <div className="bg-slate-800/60 rounded-xl p-3 border border-slate-700/60 text-xs text-slate-400 mt-4">
          <div className="flex items-center gap-2 mb-1.5">
            <img src="/logo.jpg" alt="Inzovate Technologies" className="w-6 h-6 rounded-md object-cover border border-slate-600" />
            <div className="font-semibold text-slate-200">Inzovate Technologies</div>
          </div>
          <div>CRM System v1.0.0</div>
          <div className="mt-1 text-[11px] text-slate-500">Connected: PostgreSQL</div>
        </div>
      </aside>
    </>
  );
};
