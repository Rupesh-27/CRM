import React, { useState, useEffect } from 'react';
import api from '../../api/axios';
import { StatusBadge } from '../../components/StatusBadge';
import { TutorialPromptBanner } from '../../components/tutorial/TutorialPromptBanner';
import { Link } from 'react-router-dom';
import {
  Building2,
  Mail,
  Phone,
  MessageSquare,
  FolderGit2,
  TrendingUp,
  UserCheck,
  Plus,
  ArrowRight
} from 'lucide-react';

export const CustomerDashboardPage = () => {
  const [data, setData] = useState(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const fetchDashboard = async () => {
      try {
        setLoading(true);
        const res = await api.get('/dashboard/customer');
        setData(res.data.data);
      } catch (err) {
        console.error(err);
      } finally {
        setLoading(false);
      }
    };
    fetchDashboard();
  }, []);

  if (loading) {
    return (
      <div className="flex items-center justify-center h-64">
        <div className="w-8 h-8 border-4 border-indigo-600 border-t-transparent rounded-full animate-spin" />
      </div>
    );
  }

  return (
    <div className="space-y-6 sm:space-y-8">
      {/* Tutorial Callout Banner */}
      <TutorialPromptBanner type="customer" />

      {/* Enterprise Client Header */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 pb-2 border-b border-slate-200/80">
        <div className="min-w-0">
          <h1 className="text-xl sm:text-2xl font-bold text-slate-900 tracking-tight break-words">
            {data?.welcomeMessage || 'Client Workspace'}
          </h1>
          <p className="mt-1 text-slate-500 text-xs sm:text-sm">
            Track real-time progress on your active projects and submit new software requirements
          </p>
        </div>
        <Link
          to="/customer/enquiries"
          className="px-4 py-2.5 bg-sky-600 hover:bg-sky-700 text-white font-semibold rounded-xl text-xs transition shadow-sm inline-flex items-center justify-center gap-1.5 w-full sm:w-auto"
        >
          <Plus className="w-4 h-4" />
          <span>Submit New Enquiry</span>
        </Link>
      </div>

      {/* Metrics & Assigned Executive Grid */}
      <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
        {/* Metric 1 */}
        <div className="bg-white rounded-2xl border border-slate-200/80 p-6 shadow-sm">
          <div className="flex items-center justify-between">
            <span className="text-xs font-semibold text-slate-400 uppercase">My Enquiries</span>
            <MessageSquare className="w-5 h-5 text-indigo-600" />
          </div>
          <div className="text-3xl font-extrabold text-slate-900 mt-2">{data?.totalEnquiries || 0}</div>
          <div className="text-xs text-slate-500 mt-1">Submitted requirement requests</div>
        </div>

        {/* Metric 2 */}
        <div className="bg-white rounded-2xl border border-slate-200/80 p-6 shadow-sm">
          <div className="flex items-center justify-between">
            <span className="text-xs font-semibold text-slate-400 uppercase">Active Projects</span>
            <FolderGit2 className="w-5 h-5 text-emerald-600" />
          </div>
          <div className="text-3xl font-extrabold text-emerald-600 mt-2">{data?.inProgressProjects || 0}</div>
          <div className="text-xs text-slate-500 mt-1">Out of {data?.totalProjects || 0} total projects</div>
        </div>

        {/* Assigned Rep Card */}
        <div className="bg-white rounded-2xl border border-slate-200/80 p-6 shadow-sm">
          <div className="text-xs font-semibold text-slate-400 uppercase mb-3 flex items-center gap-1.5">
            <UserCheck className="w-4 h-4 text-indigo-600" />
            <span>Dedicated Account Manager</span>
          </div>
          {data?.assignedSalesExecutiveName ? (
            <div className="space-y-1.5">
              <div className="text-base font-bold text-slate-900">{data.assignedSalesExecutiveName}</div>
              <div className="text-xs text-slate-600 flex items-center gap-1.5">
                <Mail className="w-3.5 h-3.5 text-slate-400" />
                <span>{data.assignedSalesExecutiveEmail}</span>
              </div>
              {data.assignedSalesExecutivePhone && (
                <div className="text-xs text-slate-600 flex items-center gap-1.5">
                  <Phone className="w-3.5 h-3.5 text-slate-400" />
                  <span>{data.assignedSalesExecutivePhone}</span>
                </div>
              )}
            </div>
          ) : (
            <div className="text-xs text-slate-400 italic">
              Your account manager will be assigned shortly.
            </div>
          )}
        </div>
      </div>

      {/* Projects Overview */}
      <div className="bg-white rounded-2xl border border-slate-200/80 p-6 shadow-sm">
        <div className="flex items-center justify-between mb-4">
          <h2 className="text-base font-bold text-slate-900 flex items-center gap-2">
            <FolderGit2 className="w-5 h-5 text-indigo-600" />
            <span>My Active Projects</span>
          </h2>
          <Link
            to="/customer/projects"
            className="text-xs font-semibold text-indigo-600 hover:underline flex items-center gap-0.5"
          >
            <span>View all projects</span>
            <ArrowRight className="w-3.5 h-3.5" />
          </Link>
        </div>

        <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
          {(data?.currentProjects || []).slice(0, 4).map((project) => (
            <div key={project.id} className="p-4 bg-slate-50 rounded-xl border border-slate-200/60">
              <div className="flex items-start justify-between gap-2 mb-2">
                <h4 className="font-semibold text-slate-900 text-sm">{project.name}</h4>
                <StatusBadge status={project.status} />
              </div>
              <p className="text-xs text-slate-500 line-clamp-1 mb-3">{project.description}</p>
              
              <div className="space-y-1">
                <div className="flex justify-between text-xs">
                  <span className="text-slate-500">Progress</span>
                  <span className="font-bold text-indigo-600">{project.progressPercentage}%</span>
                </div>
                <div className="w-full bg-slate-200 rounded-full h-2 overflow-hidden">
                  <div
                    className="bg-indigo-600 h-2 rounded-full"
                    style={{ width: `${project.progressPercentage}%` }}
                  />
                </div>
              </div>
            </div>
          ))}
          {(!data?.currentProjects || data.currentProjects.length === 0) && (
            <div className="col-span-full text-center py-8 text-xs text-slate-400">
              No active projects linked to your account yet.
            </div>
          )}
        </div>
      </div>
    </div>
  );
};
