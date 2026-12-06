import React, { createContext, useContext, useState, useEffect } from 'react';
import api from '../api/axios';

const AuthContext = createContext(null);

const readStoredUser = () => {
  const saved = localStorage.getItem('user') || sessionStorage.getItem('user');
  return saved ? JSON.parse(saved) : null;
};

const clearStoredSession = () => {
  localStorage.removeItem('token');
  localStorage.removeItem('user');
  sessionStorage.removeItem('token');
  sessionStorage.removeItem('user');
};

const persistSession = (authData, rememberMe) => {
  clearStoredSession();
  const storage = rememberMe ? localStorage : sessionStorage;
  storage.setItem('token', authData.accessToken);
  const userData = {
    id: authData.id,
    fullName: authData.fullName,
    email: authData.email,
    role: authData.role
  };
  storage.setItem('user', JSON.stringify(userData));
  return userData;
};

export const AuthProvider = ({ children }) => {
  const [user, setUser] = useState(readStoredUser);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const checkAuth = async () => {
      const token = localStorage.getItem('token') || sessionStorage.getItem('token');
      if (token) {
        try {
          const res = await api.get('/auth/me');
          if (res.data && res.data.data) {
            setUser(res.data.data);
            const targetStorage = localStorage.getItem('token') ? localStorage : sessionStorage;
            targetStorage.setItem('user', JSON.stringify(res.data.data));
          }
        } catch (err) {
          clearStoredSession();
          setUser(null);
        }
      }
      setLoading(false);
    };
    checkAuth();
  }, []);

  const loginEmployee = async (email, password, rememberMe = false) => {
    const res = await api.post('/auth/employee/login', { email, password, rememberMe });
    const userData = persistSession(res.data.data, rememberMe);
    setUser(userData);
    return userData;
  };

  const loginCustomer = async (email, password, rememberMe = false) => {
    const res = await api.post('/auth/customer/login', { email, password, rememberMe });
    const userData = persistSession(res.data.data, rememberMe);
    setUser(userData);
    return userData;
  };

  const registerCustomer = async (formData) => {
    const res = await api.post('/auth/customer/register', formData);
    const userData = persistSession(res.data.data, true);
    setUser(userData);
    return userData;
  };

  const logout = async () => {
    try {
      await api.post('/auth/logout');
    } catch (e) {
      // ignore
    } finally {
      const isCustomer = user?.role === 'ROLE_CUSTOMER';
      clearStoredSession();
      setUser(null);
      window.location.href = isCustomer ? '/customer/login' : '/login';
    }
  };

  const value = {
    user,
    loading,
    loginEmployee,
    loginCustomer,
    registerCustomer,
    logout,
    isAdmin: user?.role === 'ROLE_ADMIN',
    isManager: user?.role === 'ROLE_MANAGER',
    isSalesExecutive: user?.role === 'ROLE_SALES_EXECUTIVE',
    isCustomer: user?.role === 'ROLE_CUSTOMER',
    isEmployee: ['ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_SALES_EXECUTIVE'].includes(user?.role)
  };

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
};

export const useAuth = () => useContext(AuthContext);
