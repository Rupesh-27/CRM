import React, { useState } from 'react';
import { useNavigate, Link } from 'react-router-dom';
import { useAuth } from '../../context/AuthContext';
import { useTutorial } from '../../context/TutorialContext';
import { Modal } from '../../components/Modal';
import { Lock, Mail, AlertCircle, ArrowRight, Eye, EyeOff, HelpCircle, PlayCircle } from 'lucide-react';

const REMEMBERED_EMAIL_KEY = 'rememberedEmployeeEmail';

export const EmployeeLogin = () => {
  const savedEmail = localStorage.getItem(REMEMBERED_EMAIL_KEY) || '';
  const [email, setEmail] = useState(savedEmail);
  const [password, setPassword] = useState('');
  const [rememberMe, setRememberMe] = useState(Boolean(savedEmail));
  const [showPassword, setShowPassword] = useState(false);
  const [forgotOpen, setForgotOpen] = useState(false);
  const [error, setError] = useState('');
  const [loading, setLoading] = useState(false);
  const { loginEmployee } = useAuth();
  const { openTutorial } = useTutorial();
  const navigate = useNavigate();

  const handleSubmit = async (e) => {
    e.preventDefault();
    setError('');
    setLoading(true);
    try {
      const cleanEmail = email.trim();
      await loginEmployee(cleanEmail, password.trim(), rememberMe);
      if (rememberMe) {
        localStorage.setItem(REMEMBERED_EMAIL_KEY, cleanEmail);
      } else {
        localStorage.removeItem(REMEMBERED_EMAIL_KEY);
      }
      navigate('/dashboard');
    } catch (err) {
      setError(err.response?.data?.message || 'Login failed. Please verify credentials.');
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="min-h-screen bg-gradient-to-br from-slate-50 via-white to-sky-50 relative overflow-hidden flex flex-col justify-center items-center px-4 sm:px-6 lg:px-8 py-8">
      {/* Subtle ambient background glows matching Inzovate brand */}
      <div className="absolute top-1/4 -left-20 w-96 h-96 bg-sky-200/40 rounded-full blur-3xl pointer-events-none" />
      <div className="absolute bottom-1/4 -right-20 w-96 h-96 bg-blue-200/35 rounded-full blur-3xl pointer-events-none" />

      <div className="w-full max-w-md relative z-10">
        {/* Header Branding */}
        <div className="text-center mb-8">
          <div className="inline-flex items-center justify-center p-2 bg-white rounded-2xl shadow-lg shadow-sky-200/70 mb-4 border border-slate-200/90">
            <img src="/logo.jpg" alt="Inzovate Technologies" className="w-14 h-14 rounded-xl object-contain" />
          </div>
          <h2 className="text-2xl sm:text-3xl font-extrabold text-slate-900 tracking-tight">Inzovate Technologies</h2>
          <p className="mt-1 text-sm text-slate-500">Internal Employee CRM Portal</p>
        </div>

        {/* Login Card */}
        <div className="bg-white border border-slate-200/90 rounded-2xl p-6 sm:p-8 shadow-xl shadow-slate-200/60">
          {error && (
            <div className="mb-6 p-4 rounded-xl bg-rose-50 border border-rose-200 text-rose-700 text-sm flex items-center gap-2.5">
              <AlertCircle className="w-5 h-5 flex-shrink-0" />
              <span>{error}</span>
            </div>
          )}

          <form onSubmit={handleSubmit} autoComplete="on" className="space-y-5">
            <div>
              <label htmlFor="employee-email" className="block text-xs font-semibold text-slate-700 uppercase tracking-wider mb-2">
                Work Email
              </label>
              <div className="relative">
                <Mail className="w-5 h-5 absolute left-3.5 top-3 text-slate-400" />
                <input
                  id="employee-email"
                  name="email"
                  type="email"
                  autoComplete="username"
                  required
                  value={email}
                  onChange={(e) => setEmail(e.target.value)}
                  placeholder="employee@inzovate.com"
                  className="w-full pl-11 pr-4 py-2.5 bg-slate-50 border border-slate-300 rounded-xl text-slate-900 placeholder-slate-400 text-sm focus:outline-none focus:ring-2 focus:ring-sky-500 focus:bg-white focus:border-transparent transition"
                />
              </div>
            </div>

            <div>
              <label htmlFor="employee-password" className="block text-xs font-semibold text-slate-700 uppercase tracking-wider mb-2">
                Password
              </label>
              <div className="relative">
                <Lock className="w-5 h-5 absolute left-3.5 top-3 text-slate-400" />
                <input
                  id="employee-password"
                  name="password"
                  type={showPassword ? 'text' : 'password'}
                  autoComplete="current-password"
                  required
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                  placeholder="••••••••"
                  className="w-full pl-11 pr-11 py-2.5 bg-slate-50 border border-slate-300 rounded-xl text-slate-900 placeholder-slate-400 text-sm focus:outline-none focus:ring-2 focus:ring-sky-500 focus:bg-white focus:border-transparent transition"
                />
                <button
                  type="button"
                  onClick={() => setShowPassword(!showPassword)}
                  className="absolute right-3.5 top-3 text-slate-400 hover:text-slate-600 transition"
                  title={showPassword ? 'Hide password' : 'Show password'}
                >
                  {showPassword ? <EyeOff className="w-4 h-4" /> : <Eye className="w-4 h-4" />}
                </button>
              </div>
            </div>

            <div className="flex items-center justify-between gap-2 text-xs sm:text-sm">
              <label className="inline-flex items-center gap-2 text-slate-600 cursor-pointer select-none">
                <input
                  type="checkbox"
                  checked={rememberMe}
                  onChange={(e) => setRememberMe(e.target.checked)}
                  className="w-4 h-4 rounded border-slate-300 text-sky-600 focus:ring-sky-500"
                />
                <span>Remember me</span>
              </label>
              <button
                type="button"
                onClick={() => setForgotOpen(true)}
                className="font-medium text-sky-600 hover:text-sky-700 transition"
              >
                Forgot password?
              </button>
            </div>

            <button
              type="submit"
              disabled={loading}
              className="w-full mt-2 py-3 px-4 bg-gradient-to-r from-sky-500 via-sky-600 to-blue-600 hover:from-sky-400 hover:to-blue-500 text-white font-semibold rounded-xl text-sm shadow-md shadow-sky-500/25 transition flex items-center justify-center gap-2 disabled:opacity-50"
            >
              {loading ? (
                <div className="w-5 h-5 border-2 border-white border-t-transparent rounded-full animate-spin" />
              ) : (
                <>
                  <span>Sign In to CRM</span>
                  <ArrowRight className="w-4 h-4" />
                </>
              )}
            </button>
          </form>
        </div>

        {/* Customer Portal & Tutorial Links */}
        <div className="mt-6 flex flex-col items-center gap-3 text-center">
          <button
            type="button"
            onClick={() => openTutorial('employee')}
            className="inline-flex items-center gap-2 px-4 py-2 rounded-xl bg-white border border-sky-200 text-sky-700 hover:bg-sky-50 text-xs sm:text-sm font-semibold shadow-sm transition"
          >
            <PlayCircle className="w-4 h-4 text-sky-600" />
            <span>Watch Employee CRM Tutorial</span>
          </button>
          <Link
            to="/customer/login"
            className="text-sm font-medium text-sky-600 hover:text-sky-700 transition"
          >
            Are you a customer? Go to Customer Portal &rarr;
          </Link>
        </div>
      </div>

      {/* Forgot Password Assistance Modal */}
      <Modal isOpen={forgotOpen} onClose={() => setForgotOpen(false)} title="Reset Employee Password" maxWidth="max-w-md">
        <div className="space-y-4 text-sm text-slate-600">
          <div className="flex items-start gap-3 p-3.5 rounded-xl bg-sky-50 border border-sky-200 text-sky-900">
            <HelpCircle className="w-5 h-5 text-sky-600 flex-shrink-0 mt-0.5" />
            <div>
              <p className="font-semibold">Need a password reset?</p>
              <p className="text-xs text-sky-800 mt-1">
                For security, employee passwords are reset by your System Administrator inside <strong>Employee Management</strong>.
              </p>
            </div>
          </div>
          <p className="text-xs text-slate-500 leading-relaxed">
            Contact your CRM Administrator (or IT support at <span className="font-semibold text-slate-700">support@inzovate.com</span>) to issue a temporary password, then update it anytime from your profile menu.
          </p>
          <div className="flex justify-end pt-2">
            <button
              type="button"
              onClick={() => setForgotOpen(false)}
              className="px-4 py-2 bg-sky-600 hover:bg-sky-700 text-white font-semibold rounded-xl text-xs"
            >
              Got it
            </button>
          </div>
        </div>
      </Modal>
    </div>
  );
};
