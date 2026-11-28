import React, { createContext, useContext, useState, useEffect } from 'react';
import api from '../api/axios';

const AuthContext = createContext(null);

export const AuthProvider = ({ children }) => {
  const [user, setUser] = useState(() => {
    const saved = localStorage.getItem('user');
    return saved ? JSON.parse(saved) : null;
  });
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const checkAuth = async () => {
      const token = localStorage.getItem('token');
      if (token) {
        try {
          const res = await api.get('/auth/me');
          if (res.data && res.data.data) {
            setUser(res.data.data);
            localStorage.setItem('user', JSON.stringify(res.data.data));
          }
        } catch (err) {
          localStorage.removeItem('token');
          localStorage.removeItem('user');
          setUser(null);
        }
      }
      setLoading(false);
    };
    checkAuth();
  }, []);

  const loginEmployee = async (email, password) => {
    const res = await api.post('/auth/employee/login', { email, password });
    const authData = res.data.data;
    localStorage.setItem('token', authData.accessToken);
    const userData = {
      id: authData.id,
      fullName: authData.fullName,
      email: authData.email,
      role: authData.role
    };
    localStorage.setItem('user', JSON.stringify(userData));
    setUser(userData);
    return userData;
  };

  const loginCustomer = async (email, password) => {
    const res = await api.post('/auth/customer/login', { email, password });
    const authData = res.data.data;
    localStorage.setItem('token', authData.accessToken);
    const userData = {
      id: authData.id,
      fullName: authData.fullName,
      email: authData.email,
      role: authData.role
    };
    localStorage.setItem('user', JSON.stringify(userData));
    setUser(userData);
    return userData;
  };

  const registerCustomer = async (formData) => {
    const res = await api.post('/auth/customer/register', formData);
    const authData = res.data.data;
    localStorage.setItem('token', authData.accessToken);
    const userData = {
      id: authData.id,
      fullName: authData.fullName,
      email: authData.email,
      role: authData.role
    };
    localStorage.setItem('user', JSON.stringify(userData));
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
      localStorage.removeItem('token');
      localStorage.removeItem('user');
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
