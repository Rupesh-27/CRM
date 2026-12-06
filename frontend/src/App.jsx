import React from 'react';
import { BrowserRouter, Routes, Route, Navigate } from 'react-router-dom';
import { AuthProvider, useAuth } from './context/AuthContext';
import { TutorialProvider } from './context/TutorialContext';
import { SplashScreen } from './components/SplashScreen';
import { TutorialOverlay } from './components/tutorial/TutorialOverlay';
import { ProtectedRoute } from './routes/ProtectedRoute';
import { InternalLayout } from './components/InternalLayout';
import { CustomerLayout } from './components/CustomerLayout';

// Auth Pages
import { EmployeeLogin } from './pages/auth/EmployeeLogin';
import { CustomerLogin } from './pages/auth/CustomerLogin';
import { CustomerRegister } from './pages/auth/CustomerRegister';

// Internal CRM Pages
import { Dashboard } from './pages/internal/Dashboard';
import { CustomersPage } from './pages/internal/CustomersPage';
import { LeadsPage } from './pages/internal/LeadsPage';
import { FollowUpsPage } from './pages/internal/FollowUpsPage';
import { DealsPage } from './pages/internal/DealsPage';
import { ProjectsPage } from './pages/internal/ProjectsPage';
import { ReportsPage } from './pages/internal/ReportsPage';
import { EmployeeManagementPage } from './pages/internal/EmployeeManagementPage';

// Customer Portal Pages
import { CustomerDashboardPage } from './pages/customer/CustomerDashboardPage';
import { CustomerProfilePage } from './pages/customer/CustomerProfilePage';
import { CustomerEnquiriesPage } from './pages/customer/CustomerEnquiriesPage';
import { CustomerProjectsPage } from './pages/customer/CustomerProjectsPage';

const RootRedirect = () => {
  const { user, loading } = useAuth();
  if (loading) return null;
  if (!user) return <Navigate to="/login" replace />;
  if (user.role === 'ROLE_CUSTOMER') return <Navigate to="/customer/dashboard" replace />;
  return <Navigate to="/dashboard" replace />;
};

export default function App() {
  return (
    <AuthProvider>
      <TutorialProvider>
        <SplashScreen />
        <TutorialOverlay />
        <BrowserRouter>
        <Routes>
          {/* Public Authentication */}
          <Route path="/login" element={<EmployeeLogin />} />
          <Route path="/customer/login" element={<CustomerLogin />} />
          <Route path="/customer/register" element={<CustomerRegister />} />

          {/* Root Redirect */}
          <Route path="/" element={<RootRedirect />} />

          {/* Internal CRM Protected Routes */}
          <Route element={<ProtectedRoute allowedRoles={['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_SALES_EXECUTIVE']} />}>
            <Route element={<InternalLayout />}>
              <Route path="/dashboard" element={<Dashboard />} />
              <Route path="/customers" element={<CustomersPage />} />
              <Route path="/leads" element={<LeadsPage />} />
              <Route path="/followups" element={<FollowUpsPage />} />
              <Route path="/deals" element={<DealsPage />} />
              <Route path="/projects" element={<ProjectsPage />} />

              {/* Reports (Admin & Manager) */}
              <Route element={<ProtectedRoute allowedRoles={['ROLE_ADMIN', 'ROLE_MANAGER']} />}>
                <Route path="/reports" element={<ReportsPage />} />
              </Route>

              {/* Employees (Admin only) */}
              <Route element={<ProtectedRoute allowedRoles={['ROLE_ADMIN']} />}>
                <Route path="/employees" element={<EmployeeManagementPage />} />
              </Route>
            </Route>
          </Route>

          {/* Customer Portal Protected Routes */}
          <Route element={<ProtectedRoute allowedRoles={['ROLE_CUSTOMER']} />}>
            <Route element={<CustomerLayout />}>
              <Route path="/customer" element={<Navigate to="/customer/dashboard" replace />} />
              <Route path="/customer/dashboard" element={<CustomerDashboardPage />} />
              <Route path="/customer/profile" element={<CustomerProfilePage />} />
              <Route path="/customer/enquiries" element={<CustomerEnquiriesPage />} />
              <Route path="/customer/projects" element={<CustomerProjectsPage />} />
            </Route>
          </Route>

          {/* Catch all */}
          <Route path="*" element={<RootRedirect />} />
        </Routes>
      </BrowserRouter>
      </TutorialProvider>
    </AuthProvider>
  );
}
