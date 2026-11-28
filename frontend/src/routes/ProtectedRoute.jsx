import React from 'react';
import { Navigate, Outlet } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';

export const ProtectedRoute = ({ allowedRoles = [] }) => {
  const { user, loading } = useAuth();

  if (loading) {
    return (
      <div className="min-h-screen flex items-center justify-center bg-slate-50">
        <div className="flex flex-col items-center gap-3">
          <div className="w-10 h-10 border-4 border-indigo-600 border-t-transparent rounded-full animate-spin" />
          <p className="text-sm text-slate-500 font-medium">Verifying authorization...</p>
        </div>
      </div>
    );
  }

  if (!user) {
    // If route requires CUSTOMER, redirect to customer login; otherwise employee login
    const isCustomerRoute = allowedRoles.includes('ROLE_CUSTOMER');
    return <Navigate to={isCustomerRoute ? '/customer/login' : '/login'} replace />;
  }

  if (allowedRoles.length > 0 && !allowedRoles.includes(user.role)) {
    // If customer tries to access internal routes, redirect to customer dashboard
    if (user.role === 'ROLE_CUSTOMER') {
      return <Navigate to="/customer/dashboard" replace />;
    }
    // If employee tries to access customer routes or unauthorized internal page
    return <Navigate to="/dashboard" replace />;
  }

  return <Outlet />;
};
