import React from 'react';
import {
  LayoutDashboard,
  Users,
  Target,
  CalendarCheck,
  BadgeDollarSign,
  FolderGit2,
  BarChart3,
  UserCog,
  Mail,
  Lock,
  ArrowRight,
  UserCheck,
  CheckCircle2,
  TrendingUp,
  Download,
  KeyRound,
  Plus,
  MessageSquare,
  Shield,
  Clock
} from 'lucide-react';

const ROLE_META = {
  admin: { userName: 'System Administrator', roleLabel: 'Administrator', loginEmail: 'admin@inzovate.com' },
  manager: { userName: 'Sarah Jenkins', roleLabel: 'Sales Manager', loginEmail: 'manager@inzovate.com' },
  sales: { userName: 'John Doe', roleLabel: 'Sales Executive', loginEmail: 'john.sales@inzovate.com' }
};

const MockInternalShell = ({ activeNav, tutorialType = 'admin', children }) => {
  const meta = ROLE_META[tutorialType] || ROLE_META.admin;
  const allNavItems = [
    { key: 'dashboard', label: 'Dashboard', icon: LayoutDashboard, roles: ['admin', 'manager', 'sales'] },
    { key: 'customers', label: 'Customers', icon: Users, roles: ['admin', 'manager', 'sales'] },
    { key: 'leads', label: 'Leads & Enquiries', icon: Target, roles: ['admin', 'manager', 'sales'] },
    { key: 'followups', label: 'Follow-ups', icon: CalendarCheck, roles: ['admin', 'manager', 'sales'] },
    { key: 'deals', label: 'Deals & Sales', icon: BadgeDollarSign, roles: ['admin', 'manager', 'sales'] },
    { key: 'projects', label: 'Customer Projects', icon: FolderGit2, roles: ['admin', 'manager', 'sales'] },
    { key: 'reports', label: 'Reports & Analytics', icon: BarChart3, roles: ['admin', 'manager'] },
    { key: 'employees', label: 'Employee Management', icon: UserCog, roles: ['admin'] }
  ];
  const navItems = allNavItems.filter((item) => item.roles.includes(tutorialType));

  return (
    <div className="min-h-screen bg-slate-50 flex flex-col pointer-events-none select-none">
      <header className="h-16 bg-white border-b border-slate-200 px-4 sm:px-6 flex items-center justify-between">
        <div className="flex items-center gap-2.5">
          <img src="/logo.jpg" alt="Inzovate" className="w-8 h-8 rounded-xl object-contain border border-slate-200" />
          <span className="font-extrabold text-sky-700 text-sm sm:text-base tracking-tight">INZOVATE</span>
          <span className="text-xs font-semibold uppercase tracking-wider text-slate-400 border-l border-slate-200 pl-3 hidden md:inline">
            Inzovate Technologies CRM (Demo Sandbox)
          </span>
        </div>
        <div className="flex items-center gap-2.5">
          <div className="hidden sm:block text-right">
            <div className="text-sm font-semibold text-slate-800">{meta.userName}</div>
            <div className="text-xs text-indigo-600 font-medium">{meta.roleLabel}</div>
          </div>
          <div className="w-8 h-8 rounded-full bg-indigo-100 text-indigo-700 font-bold flex items-center justify-center text-sm border border-indigo-200">
            {meta.userName.charAt(0)}
          </div>
        </div>
      </header>

      <div className="flex flex-1">
        <aside className="hidden lg:flex w-60 bg-slate-900 text-slate-300 flex-col p-4 flex-shrink-0">
          <div className="px-3 py-2 text-xs font-semibold uppercase tracking-wider text-slate-500">Navigation</div>
          <div className="space-y-1">
            {navItems.map((item) => {
              const Icon = item.icon;
              const isActive = item.key === activeNav;
              return (
                <div
                  key={item.key}
                  className={`flex items-center gap-3 px-3 py-2.5 rounded-xl text-xs font-medium ${
                    isActive
                      ? 'bg-gradient-to-r from-sky-500 to-blue-600 text-white font-semibold'
                      : 'text-slate-400'
                  }`}
                >
                  <Icon className="w-4 h-4 flex-shrink-0" />
                  <span>{item.label}</span>
                </div>
              );
            })}
          </div>
        </aside>

        <main className="flex-1 min-w-0 p-4 sm:p-6 lg:p-8 max-w-6xl mx-auto w-full">
          {children}
        </main>
      </div>
    </div>
  );
};

const MockCustomerShell = ({ activeTab, children }) => {
  const tabs = [
    { key: 'dashboard', label: 'Dashboard', icon: LayoutDashboard },
    { key: 'profile', label: 'My Profile', icon: Shield },
    { key: 'enquiries', label: 'My Enquiries', icon: MessageSquare },
    { key: 'projects', label: 'My Projects', icon: FolderGit2 }
  ];

  return (
    <div className="min-h-screen bg-slate-50 flex flex-col pointer-events-none select-none">
      <header className="bg-white border-b border-slate-200">
        <div className="max-w-6xl mx-auto px-4 sm:px-6 h-16 flex items-center justify-between">
          <div className="flex items-center gap-2.5">
            <img src="/logo.jpg" alt="Inzovate" className="w-8 h-8 rounded-xl object-contain border border-slate-200" />
            <span className="font-extrabold text-sky-700 text-sm sm:text-base">INZOVATE</span>
            <span className="text-xs font-semibold uppercase tracking-wider text-slate-400 border-l border-slate-200 pl-3 hidden sm:inline">
              Customer Portal (Demo)
            </span>
          </div>
          <div className="text-right">
            <div className="text-xs sm:text-sm font-semibold text-slate-800">Elena Vance</div>
            <div className="text-[11px] text-slate-500">elena@apexrobotics.io</div>
          </div>
        </div>
        <div className="border-t border-slate-100 bg-slate-50/50 overflow-x-auto">
          <div className="max-w-6xl mx-auto px-4 sm:px-6 flex gap-2 min-w-max">
            {tabs.map((tab) => {
              const Icon = tab.icon;
              const isActive = tab.key === activeTab;
              return (
                <div
                  key={tab.key}
                  className={`flex items-center gap-2 py-3 px-3 border-b-2 text-xs sm:text-sm font-medium whitespace-nowrap ${
                    isActive
                      ? 'border-sky-600 text-sky-600 bg-sky-50/70 font-semibold'
                      : 'border-transparent text-slate-600'
                  }`}
                >
                  <Icon className="w-4 h-4" />
                  <span>{tab.label}</span>
                </div>
              );
            })}
          </div>
        </div>
      </header>

      <main className="flex-1 max-w-6xl mx-auto px-4 sm:px-6 py-6 w-full">{children}</main>
    </div>
  );
};

export const MockCRMView = ({ screen, tutorialType = 'admin' }) => {
  const meta = ROLE_META[tutorialType] || ROLE_META.admin;
  const canManageTeam = tutorialType === 'admin' || tutorialType === 'manager';

  if (screen === 'login') {
    return (
      <div className="min-h-screen bg-gradient-to-br from-slate-50 via-white to-sky-50 flex flex-col justify-center items-center px-4 py-10 pointer-events-none select-none">
        <div className="w-full max-w-md">
          <div className="text-center mb-6">
            <div className="inline-flex p-2 bg-white rounded-2xl shadow-md border border-slate-200 mb-3">
              <img src="/logo.jpg" alt="Inzovate" className="w-12 h-12 rounded-xl object-contain" />
            </div>
            <h2 className="text-2xl font-extrabold text-slate-900">Inzovate Technologies</h2>
            <p className="text-xs text-slate-500 mt-1">Internal Employee CRM Portal</p>
          </div>
          <div data-tour-id="tour-login-card" className="bg-white border border-slate-200 rounded-2xl p-6 shadow-xl space-y-4">
            <div>
              <div className="text-xs font-semibold text-slate-700 uppercase mb-1.5">Work Email</div>
              <div className="flex items-center gap-2.5 px-3 py-2.5 bg-slate-50 border border-slate-300 rounded-xl text-sm text-slate-800">
                <Mail className="w-4 h-4 text-slate-400" />
                <span>{meta.loginEmail}</span>
              </div>
            </div>
            <div>
              <div className="text-xs font-semibold text-slate-700 uppercase mb-1.5">Password</div>
              <div className="flex items-center gap-2.5 px-3 py-2.5 bg-slate-50 border border-slate-300 rounded-xl text-sm text-slate-800">
                <Lock className="w-4 h-4 text-slate-400" />
                <span>••••••••••</span>
              </div>
            </div>
            <div className="flex items-center justify-between text-xs text-slate-600">
              <span>☑ Remember me</span>
              <span className="text-sky-600 font-medium">Forgot password?</span>
            </div>
            <div className="w-full py-2.5 px-4 bg-gradient-to-r from-sky-500 to-blue-600 text-white font-semibold rounded-xl text-sm flex items-center justify-center gap-2">
              <span>Sign In to CRM</span>
              <ArrowRight className="w-4 h-4" />
            </div>
          </div>
        </div>
      </div>
    );
  }

  if (screen === 'dashboard') {
    const dashboardCards =
      tutorialType === 'manager'
        ? [
            { label: 'Sales Team Size', val: '4', sub: 'Active sales executives' },
            { label: 'Team Leads', val: '18', sub: '9 converted leads' },
            { label: 'Team Sales Won', val: '$340,000', sub: 'Total won deal revenue' },
            { label: 'Pending Follow-ups', val: '5', sub: 'Action required by team' }
          ]
        : tutorialType === 'sales'
        ? [
            { label: 'My Customers', val: '8', sub: 'Assigned clients' },
            { label: 'My Assigned Leads', val: '11', sub: '3 new inbound' },
            { label: 'My Sales Won', val: '$145,000', sub: '5 converted deals' },
            { label: 'Pending Follow-ups', val: '3', sub: 'Upcoming tasks' }
          ]
        : [
            { label: 'Total Customers', val: '24', sub: 'Active client accounts' },
            { label: 'Total Leads', val: '18', sub: '9 converted, 2 lost' },
            { label: 'Closed Sales Value', val: '$340,000', sub: 'Won converted deals' },
            { label: 'Pending Follow-ups', val: '5', sub: 'Scheduled this week' }
          ];

    const subtitle =
      tutorialType === 'manager'
        ? 'Sales Team Management & Business Performance Dashboard'
        : tutorialType === 'sales'
        ? 'Your Personal Sales Pipeline, Assigned Leads & Follow-ups'
        : 'System Administration & Full Company Analytics Dashboard';

    const overviewTitle =
      tutorialType === 'manager'
        ? 'Sales Team Overview'
        : tutorialType === 'sales'
        ? 'My Sales Workspace'
        : 'Executive Overview';

    return (
      <MockInternalShell activeNav="dashboard" tutorialType={tutorialType}>
        <div className="space-y-6">
          <div className="pb-2 border-b border-slate-200">
            <h1 className="text-xl sm:text-2xl font-bold text-slate-900">{overviewTitle}</h1>
            <p className="text-xs sm:text-sm text-slate-500 mt-1">{meta.userName} &bull; {subtitle}</p>
          </div>
          <div data-tour-id="tour-dashboard-kpis" className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
            {dashboardCards.map((c) => (
              <div key={c.label} className="bg-white rounded-xl border border-slate-200 p-4 shadow-sm">
                <div className="text-[11px] font-semibold uppercase text-slate-500">{c.label}</div>
                <div className="text-2xl font-bold text-slate-900 mt-2">{c.val}</div>
                <div className="text-xs text-slate-500 mt-1">{c.sub}</div>
              </div>
            ))}
          </div>
        </div>
      </MockInternalShell>
    );
  }

  if (screen === 'customers') {
    return (
      <MockInternalShell activeNav="customers" tutorialType={tutorialType}>
        <div className="space-y-5">
          <div className="flex items-center justify-between">
            <h1 className="text-xl font-bold text-slate-900">Customer Management</h1>
            <span className="px-3 py-2 bg-indigo-600 text-white rounded-xl text-xs font-semibold">+ Add Customer</span>
          </div>
          <div data-tour-id="tour-customers-table" className="bg-white rounded-2xl border border-slate-200 overflow-x-auto shadow-sm">
            <table className="w-full text-left text-xs sm:text-sm">
              <thead className="bg-slate-50 text-xs uppercase text-slate-500 border-b border-slate-200">
                <tr>
                  <th className="px-4 py-3">Customer & Company</th>
                  <th className="px-4 py-3">Contact</th>
                  <th className="px-4 py-3">Assigned Rep</th>
                  <th className="px-4 py-3">Status</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                <tr>
                  <td className="px-4 py-3 font-semibold text-slate-900">Alice Smith (Acme Corp)</td>
                  <td className="px-4 py-3 text-slate-600">client@acmecorp.com</td>
                  <td className="px-4 py-3 text-slate-700">John Doe</td>
                  <td className="px-4 py-3"><span className="px-2 py-0.5 rounded-full bg-emerald-50 text-emerald-700 text-xs font-semibold">ACTIVE</span></td>
                </tr>
                <tr>
                  <td className="px-4 py-3 font-semibold text-slate-900">Elena Vance (Apex Robotics)</td>
                  <td className="px-4 py-3 text-slate-600">elena@apexrobotics.io</td>
                  <td className="px-4 py-3 text-slate-700">John Doe</td>
                  <td className="px-4 py-3"><span className="px-2 py-0.5 rounded-full bg-emerald-50 text-emerald-700 text-xs font-semibold">ACTIVE</span></td>
                </tr>
              </tbody>
            </table>
          </div>
        </div>
      </MockInternalShell>
    );
  }

  if (screen === 'leads-new' || screen === 'leads-qualified') {
    const isQualified = screen === 'leads-qualified';
    return (
      <MockInternalShell activeNav="leads" tutorialType={tutorialType}>
        <div className="space-y-5">
          <div className="flex items-center justify-between">
            <h1 className="text-xl font-bold text-slate-900">Lead & Sales Opportunity Management</h1>
            <span className="px-3 py-2 bg-indigo-600 text-white rounded-xl text-xs font-semibold">+ New Lead</span>
          </div>
          <div data-tour-id="tour-leads-inbound" className="bg-white rounded-2xl border border-slate-200 overflow-x-auto shadow-sm">
            <table className="w-full text-left text-xs sm:text-sm">
              <thead className="bg-slate-50 text-xs uppercase text-slate-500 border-b border-slate-200">
                <tr>
                  <th className="px-4 py-3">Opportunity</th>
                  <th className="px-4 py-3">Value</th>
                  <th className="px-4 py-3">Status</th>
                  <th className="px-4 py-3">Assigned To</th>
                  <th className="px-4 py-3 text-right">Actions</th>
                </tr>
              </thead>
              <tbody>
                <tr>
                  <td className="px-4 py-4">
                    <div className="font-semibold text-slate-900">Apex Cloud AI Platform</div>
                    <div className="text-xs text-slate-500">Elena Vance • Source: Customer Portal</div>
                  </td>
                  <td className="px-4 py-4 font-semibold text-slate-800">$85,000</td>
                  <td className="px-4 py-4">
                    <span
                      data-tour-id="tour-lead-status-badge"
                      className={`inline-block px-2.5 py-1 rounded-full text-xs font-semibold ${
                        isQualified ? 'bg-amber-50 text-amber-700 border border-amber-200' : 'bg-sky-50 text-sky-700 border border-sky-200'
                      }`}
                    >
                      {isQualified ? 'INTERESTED' : 'NEW'}
                    </span>
                  </td>
                  <td className="px-4 py-4 text-slate-700">
                    {isQualified || tutorialType === 'sales' ? 'John Doe' : 'Unassigned'}
                  </td>
                  <td className="px-4 py-4 text-right whitespace-nowrap space-x-2">
                    {canManageTeam && (
                      <span
                        data-tour-id="tour-lead-assign-btn"
                        className="inline-flex items-center gap-1 p-1.5 rounded-lg bg-indigo-50 text-indigo-700 border border-indigo-200"
                      >
                        <UserCheck className="w-4 h-4" />
                      </span>
                    )}
                    <span
                      data-tour-id="tour-lead-convert-btn"
                      className="inline-block px-2.5 py-1 bg-emerald-50 text-emerald-700 font-semibold rounded-lg text-xs border border-emerald-200"
                    >
                      Convert
                    </span>
                  </td>
                </tr>
              </tbody>
            </table>
          </div>
        </div>
      </MockInternalShell>
    );
  }

  if (screen === 'followups') {
    return (
      <MockInternalShell activeNav="followups" tutorialType={tutorialType}>
        <div className="space-y-5">
          <div className="flex items-center justify-between">
            <h1 className="text-xl font-bold text-slate-900">Follow-up Management</h1>
            <span className="px-3 py-2 bg-indigo-600 text-white rounded-xl text-xs font-semibold">+ Schedule Follow-up</span>
          </div>
          <div className="flex gap-4 border-b border-slate-200 text-xs sm:text-sm font-semibold">
            <span className="pb-2.5 border-b-2 border-indigo-600 text-indigo-600">All Follow-ups</span>
            <span className="pb-2.5 text-slate-500 flex items-center gap-1"><Clock className="w-3.5 h-3.5 text-amber-500" /> Upcoming</span>
          </div>
          <div className="bg-white rounded-2xl border border-slate-200 overflow-x-auto shadow-sm">
            <table className="w-full text-left text-xs sm:text-sm">
              <thead className="bg-slate-50 text-xs uppercase text-slate-500 border-b border-slate-200">
                <tr>
                  <th className="px-4 py-3">Subject</th>
                  <th className="px-4 py-3">Schedule</th>
                  <th className="px-4 py-3">Status</th>
                  <th className="px-4 py-3 text-right">Action</th>
                </tr>
              </thead>
              <tbody>
                <tr>
                  <td className="px-4 py-4">
                    <div className="font-semibold text-slate-900">Architecture Scope & Pricing Call</div>
                    <div className="text-xs text-indigo-600">Lead: Apex Cloud AI Platform</div>
                  </td>
                  <td className="px-4 py-4 text-slate-600">Today, 14:00</td>
                  <td className="px-4 py-4"><span className="px-2.5 py-0.5 rounded-full bg-amber-50 text-amber-700 text-xs font-semibold">PENDING</span></td>
                  <td className="px-4 py-4 text-right">
                    <span
                      data-tour-id="tour-followup-complete"
                      className="inline-flex items-center gap-1 px-3 py-1.5 bg-emerald-50 text-emerald-700 font-semibold rounded-lg text-xs border border-emerald-200"
                    >
                      <CheckCircle2 className="w-3.5 h-3.5" />
                      <span>Mark Done</span>
                    </span>
                  </td>
                </tr>
              </tbody>
            </table>
          </div>
        </div>
      </MockInternalShell>
    );
  }

  if (screen === 'deals') {
    return (
      <MockInternalShell activeNav="deals" tutorialType={tutorialType}>
        <div className="space-y-5">
          <h1 className="text-xl font-bold text-slate-900">Sales & Deals Management</h1>
          <div data-tour-id="tour-deals-summary" className="grid grid-cols-1 sm:grid-cols-3 gap-4">
            <div className="bg-white p-5 rounded-2xl border border-slate-200 shadow-sm">
              <div className="text-xs font-semibold uppercase text-slate-400">Total Converted Revenue</div>
              <div className="text-2xl font-bold text-emerald-600 mt-1">$425,000</div>
            </div>
            <div className="bg-white p-5 rounded-2xl border border-slate-200 shadow-sm">
              <div className="text-xs font-semibold uppercase text-slate-400">New Won Deal</div>
              <div className="text-base font-bold text-slate-900 mt-1">Apex Cloud AI Platform ($85,000)</div>
            </div>
            <div className="bg-white p-5 rounded-2xl border border-slate-200 shadow-sm">
              <div className="text-xs font-semibold uppercase text-slate-400">Status</div>
              <div className="mt-2"><span className="px-2.5 py-1 rounded-full bg-emerald-50 text-emerald-700 text-xs font-semibold">WON</span></div>
            </div>
          </div>
        </div>
      </MockInternalShell>
    );
  }

  if (screen === 'projects-start' || screen === 'projects-complete') {
    const isComplete = screen === 'projects-complete';
    return (
      <MockInternalShell activeNav="projects" tutorialType={tutorialType}>
        <div className="space-y-5">
          <div className="flex items-center justify-between">
            <h1 className="text-xl font-bold text-slate-900">Customer Projects & Milestones</h1>
            {canManageTeam && (
              <span className="px-3 py-2 bg-indigo-600 text-white rounded-xl text-xs font-semibold">+ New Project</span>
            )}
          </div>
          <div className="bg-white rounded-2xl border border-slate-200 p-6 shadow-sm max-w-2xl space-y-4">
            <div className="flex items-start justify-between gap-2">
              <div>
                <h3 className="font-bold text-slate-900 text-lg">Apex Cloud AI Platform Delivery</h3>
                <div className="text-xs font-semibold text-indigo-600">Client: Elena Vance (Apex Robotics)</div>
              </div>
              <span className={`px-2.5 py-1 rounded-full text-xs font-semibold ${isComplete ? 'bg-emerald-50 text-emerald-700' : 'bg-sky-50 text-sky-700'}`}>
                {isComplete ? 'COMPLETED' : 'IN_PROGRESS'}
              </span>
            </div>

            <div data-tour-id="tour-project-progress" className="space-y-1.5 bg-slate-50 p-4 rounded-xl border border-slate-100">
              <div className="flex justify-between text-xs font-medium">
                <span className="text-slate-600">Progress Completion</span>
                <span className="text-slate-900 font-bold">{isComplete ? '100%' : '25%'}</span>
              </div>
              <div className="w-full bg-slate-200 rounded-full h-2.5 overflow-hidden">
                <div className="bg-indigo-600 h-2.5 rounded-full" style={{ width: isComplete ? '100%' : '25%' }} />
              </div>
              {isComplete && (
                <div className="text-xs text-emerald-700 font-medium pt-1">
                  Latest Milestone: Production Deployment & Client Handover Completed
                </div>
              )}
            </div>

            <div data-tour-id="tour-project-team" className="flex flex-wrap items-center justify-between gap-3 pt-2 border-t border-slate-100 text-xs">
              <div>
                <span className="font-semibold text-slate-700">Assigned Team: </span>
                <span className="text-slate-600">Core Engineering Squad</span>
              </div>
              <span className="inline-flex items-center gap-1.5 px-3 py-1.5 bg-indigo-50 text-indigo-700 font-semibold rounded-lg border border-indigo-200">
                <TrendingUp className="w-3.5 h-3.5" />
                <span>Update Progress & Milestone</span>
              </span>
            </div>
          </div>
        </div>
      </MockInternalShell>
    );
  }

  if (screen === 'reports-admin') {
    const isAdminTour = tutorialType === 'admin';
    return (
      <MockInternalShell activeNav="reports" tutorialType={tutorialType}>
        <div className="space-y-6">
          <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3">
            <div>
              <h1 className="text-xl font-bold text-slate-900">
                {isAdminTour ? 'CRM Analytics & Employee Control' : 'CRM Analytics & Sales Reports'}
              </h1>
              <p className="text-xs text-slate-500">
                {isAdminTour ? 'Executive reporting & staff access administration' : 'Pipeline conversion analytics & representative contributions'}
              </p>
            </div>
            <span
              data-tour-id="tour-export-pdf-btn"
              className="inline-flex items-center gap-2 px-4 py-2.5 bg-gradient-to-r from-sky-500 to-blue-600 text-white font-semibold text-xs sm:text-sm rounded-xl shadow-md"
            >
              <Download className="w-4 h-4" />
              <span>Export PDF Report</span>
            </span>
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
            <div className="bg-white rounded-2xl border border-slate-200 p-5 shadow-sm">
              <div className="text-xs font-semibold uppercase text-slate-400">Opportunity Conversion Rate</div>
              <div className="text-3xl font-extrabold text-indigo-600 mt-1">50.0%</div>
              <div className="text-xs text-slate-500 mt-1">Monthly sales & rep performance synced</div>
            </div>
            {isAdminTour ? (
              <div className="bg-white rounded-2xl border border-slate-200 p-5 shadow-sm flex items-center justify-between">
                <div>
                  <div className="text-xs font-semibold uppercase text-slate-400">Employee Access</div>
                  <div className="text-sm font-bold text-slate-900 mt-1">John Doe • Sales Executive</div>
                </div>
                <span className="inline-flex items-center gap-1 px-2.5 py-1 rounded-lg bg-slate-100 text-slate-700 text-xs font-semibold">
                  <KeyRound className="w-3.5 h-3.5" />
                  <span>Reset Password</span>
                </span>
              </div>
            ) : (
              <div className="bg-white rounded-2xl border border-slate-200 p-5 shadow-sm">
                <div className="text-xs font-semibold uppercase text-slate-400">Top Sales Representative</div>
                <div className="text-lg font-bold text-emerald-700 mt-1">John Doe • $145,000 Won</div>
                <div className="text-xs text-slate-500 mt-1">Real-time team revenue ranking</div>
              </div>
            )}
          </div>
        </div>
      </MockInternalShell>
    );
  }

  // CUSTOMER PORTAL TUTORIAL MOCK SCREENS
  if (screen === 'cust-login') {
    return (
      <div className="min-h-screen bg-slate-100 flex flex-col justify-center items-center px-4 py-10 pointer-events-none select-none">
        <div className="w-full max-w-md">
          <div className="text-center mb-6">
            <div className="inline-flex p-2 bg-white rounded-2xl shadow-md border border-slate-200 mb-3">
              <img src="/logo.jpg" alt="Inzovate" className="w-12 h-12 rounded-xl object-contain" />
            </div>
            <h2 className="text-2xl font-extrabold text-slate-900">Customer Portal</h2>
            <p className="text-xs text-slate-500 mt-1">Inzovate Technologies Client Services</p>
          </div>
          <div data-tour-id="tour-cust-login-card" className="bg-white border border-slate-200 rounded-2xl p-6 shadow-xl space-y-4">
            <div className="px-3 py-2.5 bg-slate-50 border border-slate-300 rounded-xl text-sm text-slate-700">elena@apexrobotics.io</div>
            <div className="px-3 py-2.5 bg-slate-50 border border-slate-300 rounded-xl text-sm text-slate-700">••••••••••</div>
            <div className="w-full py-2.5 px-4 bg-gradient-to-r from-sky-500 to-blue-600 text-white font-semibold rounded-xl text-sm text-center">
              Sign In as Customer &rarr;
            </div>
          </div>
        </div>
      </div>
    );
  }

  if (screen === 'cust-dashboard') {
    return (
      <MockCustomerShell activeTab="dashboard">
        <div className="space-y-6">
          <div className="pb-2 border-b border-slate-200">
            <h1 className="text-xl sm:text-2xl font-bold text-slate-900">Elena Vance &bull; Client Workspace</h1>
            <p className="text-xs sm:text-sm text-slate-500 mt-1">Track real-time progress on your projects and submit requirements</p>
          </div>
          <div data-tour-id="tour-cust-dashboard-cards" className="grid grid-cols-1 md:grid-cols-3 gap-4">
            <div className="bg-white rounded-2xl border border-slate-200 p-5 shadow-sm">
              <div className="text-xs font-semibold uppercase text-slate-400">My Enquiries</div>
              <div className="text-2xl font-extrabold text-slate-900 mt-2">2</div>
            </div>
            <div className="bg-white rounded-2xl border border-slate-200 p-5 shadow-sm">
              <div className="text-xs font-semibold uppercase text-slate-400">Active Projects</div>
              <div className="text-2xl font-extrabold text-emerald-600 mt-2">1</div>
            </div>
            <div className="bg-white rounded-2xl border border-slate-200 p-5 shadow-sm">
              <div className="text-xs font-semibold uppercase text-slate-400">Dedicated Account Manager</div>
              <div className="text-sm font-bold text-slate-900 mt-2">John Doe</div>
              <div className="text-xs text-slate-500">john.sales@inzovate.com</div>
            </div>
          </div>
        </div>
      </MockCustomerShell>
    );
  }

  if (screen === 'cust-enquiries') {
    return (
      <MockCustomerShell activeTab="enquiries">
        <div className="space-y-5">
          <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3">
            <h1 className="text-xl font-bold text-slate-900">My Service Enquiries</h1>
            <span
              data-tour-id="tour-cust-enquiry-btn"
              className="inline-flex items-center gap-2 px-4 py-2.5 bg-indigo-600 text-white font-semibold rounded-xl text-xs sm:text-sm"
            >
              <Plus className="w-4 h-4" />
              <span>Submit New Enquiry</span>
            </span>
          </div>
          <div className="bg-white rounded-2xl border border-slate-200 p-5 shadow-sm">
            <div className="font-semibold text-slate-900">Cloud AI Platform Expansion</div>
            <div className="text-xs text-slate-500 mt-1">Estimated Budget: $85,000 • Status: INTERESTED</div>
          </div>
        </div>
      </MockCustomerShell>
    );
  }

  if (screen === 'cust-projects') {
    return (
      <MockCustomerShell activeTab="projects">
        <div className="space-y-5">
          <h1 className="text-xl font-bold text-slate-900">My Projects & Delivery Milestones</h1>
          <div className="bg-white rounded-2xl border border-slate-200 p-6 shadow-sm space-y-5">
            <div className="flex items-center justify-between">
              <div>
                <h3 className="text-lg font-bold text-slate-900">Apex Cloud AI Platform Delivery</h3>
                <div className="text-xs text-slate-500">Assigned Engineering Unit: Core Engineering Squad</div>
              </div>
              <span className="px-2.5 py-1 rounded-full bg-emerald-50 text-emerald-700 text-xs font-semibold">COMPLETED</span>
            </div>
            <div data-tour-id="tour-cust-project-progress" className="bg-slate-50 p-4 rounded-xl border border-slate-100 space-y-2">
              <div className="flex justify-between text-xs font-semibold">
                <span className="text-slate-700">Project Completion</span>
                <span className="text-indigo-600 font-bold">100%</span>
              </div>
              <div className="w-full bg-slate-200 rounded-full h-3 overflow-hidden">
                <div className="bg-indigo-600 h-3 rounded-full" style={{ width: '100%' }} />
              </div>
              <div className="text-xs text-emerald-700 font-medium pt-1">
                ✓ Sprint Update: Production Handover & UAT Completed
              </div>
            </div>
          </div>
        </div>
      </MockCustomerShell>
    );
  }

  // cust-profile
  return (
    <MockCustomerShell activeTab="profile">
      <div className="max-w-2xl mx-auto space-y-5">
        <h1 className="text-xl font-bold text-slate-900">My Customer Profile</h1>
        <div className="bg-white rounded-2xl border border-slate-200 p-5 shadow-sm space-y-3 text-sm">
          <div className="font-semibold text-slate-800">Elena Vance • Apex Robotics Inc.</div>
          <div className="text-xs text-slate-500">elena@apexrobotics.io • +1-555-0199</div>
        </div>
        <div data-tour-id="tour-cust-security-card" className="bg-white rounded-2xl border border-slate-200 p-5 shadow-sm flex items-center justify-between gap-3">
          <div>
            <div className="font-bold text-slate-900 text-sm">Account Security & Password</div>
            <div className="text-xs text-slate-500">Change your password anytime to keep your portal secure</div>
          </div>
          <span className="px-3 py-2 bg-slate-100 text-slate-800 font-semibold rounded-xl text-xs border border-slate-200">
            Change Password
          </span>
        </div>
      </div>
    </MockCustomerShell>
  );
};
