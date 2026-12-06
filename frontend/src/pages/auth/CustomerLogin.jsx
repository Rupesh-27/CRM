import React, { useState } from 'react';
import { useNavigate, Link } from 'react-router-dom';
import { useAuth } from '../../context/AuthContext';
import { useTutorial } from '../../context/TutorialContext';
import { Modal } from '../../components/Modal';
import { Lock, Mail, AlertCircle, ArrowRight, Eye, EyeOff, HelpCircle, PlayCircle } from 'lucide-react';

const REMEMBERED_CUST_EMAIL_KEY = 'rememberedCustomerEmail';

export const CustomerLogin = () => {
  const savedEmail = localStorage.getItem(REMEMBERED_CUST_EMAIL_KEY) || '';
  const [email, setEmail] = useState(savedEmail);
  const [password, setPassword] = useState('');
  const [rememberMe, setRememberMe] = useState(Boolean(savedEmail));
  const [showPassword, setShowPassword] = useState(false);
  const [forgotOpen, setForgotOpen] = useState(false);
  const [error, setError] = useState('');
  const [loading, setLoading] = useState(false);
  const { loginCustomer } = useAuth();
  const { openTutorial } = useTutorial();
  const navigate = useNavigate();

  const handleSubmit = async (e) => {
    e.preventDefault();
    setError('');
    setLoading(true);
    try {
      const cleanEmail = email.trim();
      await loginCustomer(cleanEmail, password.trim(), rememberMe);
      if (rememberMe) {
        localStorage.setItem(REMEMBERED_CUST_EMAIL_KEY, cleanEmail);
      } else {
        localStorage.removeItem(REMEMBERED_CUST_EMAIL_KEY);
      }
      navigate('/customer/dashboard');
    } catch (err) {
      setError(err.response?.data?.message || 'Login failed. Please verify credentials.');
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="min-h-screen bg-slate-100 flex flex-col justify-center items-center px-4 sm:px-6 lg:px-8 py-8">
      <div className="w-full max-w-md">
        {/* Header Branding */}
        <div className="text-center mb-8">
          <div className="inline-flex items-center justify-center p-2 bg-white rounded-2xl shadow-xl shadow-indigo-200 mb-4 border border-slate-200">
            <img src="/logo.jpg" alt="Inzovate Technologies" className="w-14 h-14 rounded-xl object-contain" />
          </div>
          <h2 className="text-2xl sm:text-3xl font-extrabold text-slate-900 tracking-tight">Customer Portal</h2>
          <p className="mt-1 text-sm text-slate-500">Inzovate Technologies Client Services</p>
        </div>

        {/* Login Card */}
        <div className="bg-white border border-slate-200 rounded-2xl p-6 sm:p-8 shadow-xl">
          {error && (
            <div className="mb-6 p-4 rounded-xl bg-rose-50 border border-rose-200 text-rose-700 text-sm flex items-center gap-2.5">
              <AlertCircle className="w-5 h-5 flex-shrink-0" />
              <span>{error}</span>
            </div>
          )}

          <form onSubmit={handleSubmit} autoComplete="on" className="space-y-5">
            <div>
              <label htmlFor="customer-email" className="block text-xs font-semibold text-slate-700 uppercase tracking-wider mb-2">
                Email Address
              </label>
              <div className="relative">
                <Mail className="w-5 h-5 absolute left-3.5 top-3 text-slate-400" />
                <input
                  id="customer-email"
                  name="email"
                  type="email"
                  autoComplete="username"
                  required
                  value={email}
                  onChange={(e) => setEmail(e.target.value)}
                  placeholder="your.email@company.com"
                  className="w-full pl-11 pr-4 py-2.5 bg-slate-50 border border-slate-300 rounded-xl text-slate-900 placeholder-slate-400 text-sm focus:outline-none focus:ring-2 focus:ring-indigo-500 focus:border-transparent transition"
                />
              </div>
            </div>

            <div>
              <label htmlFor="customer-password" className="block text-xs font-semibold text-slate-700 uppercase tracking-wider mb-2">
                Password
              </label>
              <div className="relative">
                <Lock className="w-5 h-5 absolute left-3.5 top-3 text-slate-400" />
                <input
                  id="customer-password"
                  name="password"
                  type={showPassword ? 'text' : 'password'}
                  autoComplete="current-password"
                  required
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                  placeholder="••••••••"
                  className="w-full pl-11 pr-11 py-2.5 bg-slate-50 border border-slate-300 rounded-xl text-slate-900 placeholder-slate-400 text-sm focus:outline-none focus:ring-2 focus:ring-indigo-500 focus:border-transparent transition"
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
                  <span>Sign In as Customer</span>
                  <ArrowRight className="w-4 h-4" />
                </>
              )}
            </button>
          </form>
        </div>

        {/* Tutorial & Links */}
        <div className="mt-6 space-y-3">
          <div className="text-center">
            <button
              type="button"
              onClick={() => openTutorial('customer')}
              className="inline-flex items-center gap-2 px-4 py-2 rounded-xl bg-white border border-sky-200 text-sky-700 hover:bg-sky-50 text-xs sm:text-sm font-semibold shadow-sm transition"
            >
              <PlayCircle className="w-4 h-4 text-sky-600" />
              <span>Watch Customer Portal Tutorial</span>
            </button>
          </div>
          <div className="flex items-center justify-between text-sm">
            <Link to="/customer/register" className="font-medium text-indigo-600 hover:text-indigo-500">
              Register new account &rarr;
            </Link>
            <Link to="/login" className="font-medium text-slate-500 hover:text-slate-700">
              Employee Login &rarr;
            </Link>
          </div>
        </div>
      </div>

      {/* Forgot Password Modal */}
      <Modal isOpen={forgotOpen} onClose={() => setForgotOpen(false)} title="Customer Password Recovery" maxWidth="max-w-md">
        <div className="space-y-4 text-sm text-slate-600">
          <div className="flex items-start gap-3 p-3.5 rounded-xl bg-sky-50 border border-sky-200 text-sky-900">
            <HelpCircle className="w-5 h-5 text-sky-600 flex-shrink-0 mt-0.5" />
            <div>
              <p className="font-semibold">Need help accessing your account?</p>
              <p className="text-xs text-sky-800 mt-1">
                Reach out to your Inzovate Account Manager or email <span className="font-semibold">support@inzovate.com</span> from your registered company email address.
              </p>
            </div>
          </div>
          <p className="text-xs text-slate-500">
            Once signed in, you can change your password anytime under <strong>My Profile &rarr; Account Security</strong>.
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
