import React, { useState, useEffect } from 'react';
import { useAuth } from '../../context/AuthContext';
import api from '../../api/axios';
import { StatCard } from '../../components/StatCard';
import { StatusBadge } from '../../components/StatusBadge';
import { TutorialPromptBanner } from '../../components/tutorial/TutorialPromptBanner';
import { getTutorialRoleType } from '../../data/tutorialSteps';
import {
  Users,
  Target,
  BadgeDollarSign,
  CalendarCheck,
  FolderGit2,
  TrendingUp,
  UserCheck,
  Clock,
  ArrowUpRight,
} from 'lucide-react';
import { Link } from 'react-router-dom';

export const Dashboard = () => {
  const { user, isAdmin, isManager, isSalesExecutive } = useAuth();
  const [data, setData] = useState(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const fetchDashboard = async () => {
      try {
        let endpoint = '/dashboard/sales';
        if (isAdmin) endpoint = '/dashboard/admin';
        else if (isManager) endpoint = '/dashboard/manager';

        const res = await api.get(endpoint);
        setData(res.data.data);
      } catch (err) {
        console.error('Failed to load dashboard:', err);
      } finally {
        setLoading(false);
      }
    };
    fetchDashboard();
  }, [isAdmin, isManager, isSalesExecutive]);

  if (loading) {
    return (
      <div className="flex items-center justify-center h-64">
        <div className="w-8 h-8 border-4 border-indigo-600 border-t-transparent rounded-full animate-spin" />
      </div>
    );
  }

  return (
    <div className="space-y-6 sm:space-y-8">
      {/* Role-Specific Tutorial Callout Banner */}
      <TutorialPromptBanner type={getTutorialRoleType(user?.role)} />

      {/* Enterprise Page Header */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 pb-2 border-b border-slate-200/80">
        <div className="min-w-0">
          <h1 className="text-xl sm:text-2xl font-bold text-slate-900 tracking-tight break-words">
            {isAdmin && 'Executive Overview'}
            {isManager && 'Sales Team Overview'}
            {isSalesExecutive && 'My Sales Workspace'}
          </h1>
          <p className="mt-1 text-slate-500 text-xs sm:text-sm">
            {user?.fullName} &bull;{' '}
            {isAdmin && 'Company-wide analytics, revenue pipeline, and team performance'}
            {isManager && 'Team pipeline velocity, lead assignments, and active projects'}
            {isSalesExecutive && 'Assigned leads, follow-ups, and personal deal pipeline'}
          </p>
        </div>
        <div className="flex flex-wrap gap-2 w-full sm:w-auto">
          <Link
            to="/leads"
            className="px-4 py-2 bg-sky-600 hover:bg-sky-700 text-white font-semibold rounded-xl text-xs transition shadow-sm"
          >
            + New Lead
          </Link>
          <Link
            to="/followups"
            className="px-4 py-2 bg-white text-slate-700 border border-slate-300 font-semibold rounded-xl text-xs hover:bg-slate-50 transition"
          >
            Follow-ups
          </Link>
        </div>
      </div>

      {/* ADMIN METRICS */}
      {isAdmin && data && (
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-5">
          <StatCard
            title="Total Customers"
            value={data.totalCustomers}
            subtitle="Active client accounts"
            icon={Users}
            color="indigo"
          />
          <StatCard
            title="Total Leads"
            value={data.totalLeads}
            subtitle={`${data.convertedLeads} converted, ${data.lostLeads} lost`}
            icon={Target}
            color="purple"
          />
          <StatCard
            title="Closed Sales Value"
            value={`$${Number(data.totalSalesValue || 0).toLocaleString()}`}
            subtitle="Won converted deals"
            icon={BadgeDollarSign}
            color="emerald"
          />
          <StatCard
            title="Pending Follow-ups"
            value={data.pendingFollowUps}
            subtitle={`Out of ${data.totalFollowUps} total`}
            icon={CalendarCheck}
            color="amber"
          />
        </div>
      )}

      {/* MANAGER METRICS */}
      {isManager && data && (
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-5">
          <StatCard
            title="Sales Team Size"
            value={data.totalTeamMembers}
            subtitle="Active sales executives"
            icon={UserCheck}
            color="indigo"
          />
          <StatCard
            title="Team Leads"
            value={data.totalTeamLeads}
            subtitle={`${data.convertedLeads} converted leads`}
            icon={Target}
            color="purple"
          />
          <StatCard
            title="Team Sales Won"
            value={`$${Number(data.teamSalesPerformance || 0).toLocaleString()}`}
            subtitle="Total won deal revenue"
            icon={BadgeDollarSign}
            color="emerald"
          />
          <StatCard
            title="Pending Follow-ups"
            value={data.pendingFollowUps}
            subtitle="Action required by team"
            icon={CalendarCheck}
            color="amber"
          />
        </div>
      )}

      {/* SALES EXECUTIVE METRICS */}
      {isSalesExecutive && data && (
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-5">
          <StatCard
            title="My Customers"
            value={data.myAssignedCustomers}
            subtitle="Assigned clients"
            icon={Users}
            color="indigo"
          />
          <StatCard
            title="My Assigned Leads"
            value={data.myAssignedLeads}
            subtitle={`${data.newEnquiries} new inbound`}
            icon={Target}
            color="purple"
          />
          <StatCard
            title="My Sales Won"
            value={`$${Number(data.personalSalesPerformance || 0).toLocaleString()}`}
            subtitle={`${data.convertedLeads} converted`}
            icon={BadgeDollarSign}
            color="emerald"
          />
          <StatCard
            title="Pending Follow-ups"
            value={data.pendingFollowUps}
            subtitle="Upcoming tasks"
            icon={Clock}
            color="amber"
          />
        </div>
      )}

      {/* RECENT LEADS & UPCOMING FOLLOW-UPS TABLES */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-8">
        {/* Recent Leads */}
        <div className="bg-white rounded-2xl border border-slate-200/80 p-6 shadow-sm">
          <div className="flex items-center justify-between mb-4">
            <h2 className="text-base font-bold text-slate-900 flex items-center gap-2">
              <Target className="w-5 h-5 text-indigo-600" />
              <span>Recent Leads</span>
            </h2>
            <Link to="/leads" className="text-xs font-semibold text-indigo-600 hover:underline flex items-center gap-0.5">
              <span>View all</span>
              <ArrowUpRight className="w-3.5 h-3.5" />
            </Link>
          </div>

          <div className="overflow-x-auto">
            <table className="w-full text-left text-sm">
              <thead className="text-xs text-slate-400 uppercase border-b border-slate-100">
                <tr>
                  <th className="py-2.5 font-semibold">Lead Title</th>
                  <th className="py-2.5 font-semibold">Est. Value</th>
                  <th className="py-2.5 font-semibold">Status</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {(data?.recentLeads || data?.myLeads || []).slice(0, 5).map((lead) => (
                  <tr key={lead.id} className="hover:bg-slate-50/50">
                    <td className="py-3">
                      <div className="font-semibold text-slate-900">{lead.title}</div>
                      <div className="text-xs text-slate-400">{lead.contactName || lead.customerName}</div>
                    </td>
                    <td className="py-3 font-medium text-slate-700">
                      ${Number(lead.estimatedValue || 0).toLocaleString()}
                    </td>
                    <td className="py-3">
                      <StatusBadge status={lead.status} />
                    </td>
                  </tr>
                ))}
                {(!data?.recentLeads && !data?.myLeads) ||
                  ((data?.recentLeads?.length || 0) === 0 && (data?.myLeads?.length || 0) === 0 && (
                    <tr>
                      <td colSpan={3} className="py-6 text-center text-slate-400 text-xs">
                        No leads recorded yet.
                      </td>
                    </tr>
                  ))}
              </tbody>
            </table>
          </div>
        </div>

        {/* Upcoming Follow-ups */}
        <div className="bg-white rounded-2xl border border-slate-200/80 p-6 shadow-sm">
          <div className="flex items-center justify-between mb-4">
            <h2 className="text-base font-bold text-slate-900 flex items-center gap-2">
              <CalendarCheck className="w-5 h-5 text-indigo-600" />
              <span>Upcoming Follow-ups</span>
            </h2>
            <Link to="/followups" className="text-xs font-semibold text-indigo-600 hover:underline flex items-center gap-0.5">
              <span>View all</span>
              <ArrowUpRight className="w-3.5 h-3.5" />
            </Link>
          </div>

          <div className="overflow-x-auto">
            <table className="w-full text-left text-sm">
              <thead className="text-xs text-slate-400 uppercase border-b border-slate-100">
                <tr>
                  <th className="py-2.5 font-semibold">Subject</th>
                  <th className="py-2.5 font-semibold">Scheduled</th>
                  <th className="py-2.5 font-semibold">Status</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {(data?.upcomingFollowUps || data?.myUpcomingFollowUps || []).slice(0, 5).map((f) => (
                  <tr key={f.id} className="hover:bg-slate-50/50">
                    <td className="py-3">
                      <div className="font-semibold text-slate-900">{f.title}</div>
                      <div className="text-xs text-slate-400">{f.customerName || f.leadTitle}</div>
                    </td>
                    <td className="py-3 text-xs text-slate-600">
                      <div className="font-medium">{f.scheduledDate}</div>
                      <div className="text-slate-400">{f.scheduledTime || 'No time set'}</div>
                    </td>
                    <td className="py-3">
                      <StatusBadge status={f.status} />
                    </td>
                  </tr>
                ))}
                {(!data?.upcomingFollowUps && !data?.myUpcomingFollowUps) ||
                  ((data?.upcomingFollowUps?.length || 0) === 0 && (data?.myUpcomingFollowUps?.length || 0) === 0 && (
                    <tr>
                      <td colSpan={3} className="py-6 text-center text-slate-400 text-xs">
                        No upcoming follow-ups scheduled.
                      </td>
                    </tr>
                  ))}
              </tbody>
            </table>
          </div>
        </div>
      </div>
    </div>
  );
};
