export const getTutorialRoleType = (role) => {
  switch (role) {
    case 'ROLE_MANAGER':
      return 'manager';
    case 'ROLE_SALES_EXECUTIVE':
      return 'sales';
    case 'ROLE_CUSTOMER':
      return 'customer';
    case 'ROLE_ADMIN':
    default:
      return 'admin';
  }
};

export const ADMIN_TUTORIAL_STEPS = [
  {
    id: 'admin-login',
    screen: 'login',
    targetId: 'tour-login-card',
    role: 'Administrator',
    title: '1. Administrator Portal Login',
    description:
      'Sign in with your @inzovate.com administrator credentials. Checking Remember Me keeps you signed in for 30 days.',
    voiceText:
      'Step 1. Administrators sign in at the internal portal using their Inzovate work email and password.'
  },
  {
    id: 'admin-dashboard',
    screen: 'dashboard',
    targetId: 'tour-dashboard-kpis',
    role: 'Administrator',
    title: '2. Organization-Wide Analytics Dashboard',
    description:
      'Monitor company-wide totals: active Customers, total Leads, Closed Sales Value across all reps, and Pending Follow-ups.',
    voiceText:
      'Step 2. The Administrator Dashboard displays real-time organization metrics, including total customers, leads, won sales revenue, and pending follow-ups.'
  },
  {
    id: 'admin-customers',
    screen: 'customers',
    targetId: 'tour-customers-table',
    role: 'Administrator',
    title: '3. Full Customer Directory & Oversight',
    description:
      'Search, edit, assign sales reps, or safely deactivate customer accounts across the entire company.',
    voiceText:
      'Step 3. Under Customers, administrators can search client records, review assigned executives, or manage active customer accounts.'
  },
  {
    id: 'admin-leads-inbound',
    screen: 'leads-new',
    targetId: 'tour-leads-inbound',
    role: 'Administrator',
    title: '4. Leads & Customer Portal Enquiries',
    description:
      'View every prospect added by sales staff or submitted directly by clients through the Customer Portal.',
    voiceText:
      'Step 4. Inbound enquiries from the Customer Portal and staff-created opportunities appear together in Leads and Enquiries.'
  },
  {
    id: 'admin-leads-assign',
    screen: 'leads-new',
    targetId: 'tour-lead-assign-btn',
    role: 'Administrator',
    title: '5. Assign Leads to Sales Executives',
    description:
      'Use the Assign action to route unassigned opportunities to any active Sales Executive.',
    voiceText:
      'Step 5. Click the Assign icon to route unassigned leads directly to a Sales Executive.'
  },
  {
    id: 'admin-leads-qualify',
    screen: 'leads-qualified',
    targetId: 'tour-lead-status-badge',
    role: 'Administrator',
    title: '6. Track Qualification Progress',
    description:
      'Track each opportunity from NEW through CONTACTED and INTERESTED as sales conversations advance.',
    voiceText:
      'Step 6. Lead status badges update live from New to Contacted and Interested as deals move forward.'
  },
  {
    id: 'admin-followups',
    screen: 'followups',
    targetId: 'tour-followup-complete',
    role: 'Administrator',
    title: '7. Supervise Follow-Up Schedules',
    description:
      'Monitor Upcoming and Overdue team calls across all executives and resolve completed touchpoints.',
    voiceText:
      'Step 7. In Follow-ups, monitor upcoming and overdue client calls across the company and mark completed tasks done.'
  },
  {
    id: 'admin-leads-convert',
    screen: 'leads-qualified',
    targetId: 'tour-lead-convert-btn',
    role: 'Administrator',
    title: '8. Convert Qualified Lead to Won Deal',
    description:
      'Clicking Convert automatically creates the Customer record, sets the lead to CONVERTED, and opens a WON Deal.',
    voiceText:
      'Step 8. Clicking Convert automatically creates the customer account and records a closed Won Deal.'
  },
  {
    id: 'admin-deals',
    screen: 'deals',
    targetId: 'tour-deals-summary',
    role: 'Administrator',
    title: '9. Company Revenue & Deals Pipeline',
    description:
      'Review total converted company revenue and every OPEN, WON, or LOST deal in real time.',
    voiceText:
      'Step 9. Deals and Sales tracks total company revenue and gives full visibility into active and won contracts.'
  },
  {
    id: 'admin-projects-init',
    screen: 'projects-start',
    targetId: 'tour-project-team',
    role: 'Administrator',
    title: '10. Initialize Projects & Assign Teams',
    description:
      'Launch customer delivery projects linked to won deals and assign the responsible engineering squad.',
    voiceText:
      'Step 10. Under Customer Projects, launch delivery projects linked to closed deals and assign engineering teams.'
  },
  {
    id: 'admin-projects-milestone',
    screen: 'projects-complete',
    targetId: 'tour-project-progress',
    role: 'Administrator',
    title: '11. Project Milestones & Client Portal Sync',
    description:
      'Milestone updates advance progress from 0% to 100% COMPLETED and sync immediately to the Customer Portal.',
    voiceText:
      'Step 11. Posting milestone updates moves progress to 100 percent Completed and syncs live to the customer portal.'
  },
  {
    id: 'admin-reports-employees',
    screen: 'reports-admin',
    targetId: 'tour-export-pdf-btn',
    role: 'Administrator (Exclusive)',
    title: '12. PDF Reports & Employee Access Control',
    description:
      'Download official PDF sales audit reports and manage staff accounts, roles, activations, and password resets.',
    voiceText:
      'Step 12. Administrators can export branded PDF sales reports and manage employee accounts, roles, and password resets.'
  }
];

export const MANAGER_TUTORIAL_STEPS = [
  {
    id: 'mgr-login',
    screen: 'login',
    targetId: 'tour-login-card',
    role: 'Sales Manager',
    title: '1. Sales Manager Portal Login',
    description:
      'Sign in with your manager @inzovate.com account. Notice your portal is tailored for team oversight and project delivery.',
    voiceText:
      'Step 1. Sales Managers sign in at the internal portal to manage team leads, deals, projects, and reports.'
  },
  {
    id: 'mgr-dashboard',
    screen: 'dashboard',
    targetId: 'tour-dashboard-kpis',
    role: 'Sales Manager',
    title: '2. Team Sales & Pipeline Dashboard',
    description:
      'View your Sales Team Size, Total Team Leads, Team Sales Won revenue, and Pending Team Follow-ups.',
    voiceText:
      'Step 2. Your Manager Dashboard highlights team size, total team leads, team sales won, and pending follow-ups.'
  },
  {
    id: 'mgr-customers',
    screen: 'customers',
    targetId: 'tour-customers-table',
    role: 'Sales Manager',
    title: '3. Client Accounts & Rep Assignments',
    description:
      'Review all company customers, edit client information, and verify which Sales Executive owns each account.',
    voiceText:
      'Step 3. Under Customers, review all client profiles and check which sales executive manages each account.'
  },
  {
    id: 'mgr-leads-assign',
    screen: 'leads-new',
    targetId: 'tour-lead-assign-btn',
    role: 'Sales Manager',
    title: '4. Assign Inbound Leads to Your Team',
    description:
      'Inspect incoming Customer Portal enquiries and click Assign to distribute leads to your Sales Executives.',
    voiceText:
      'Step 4. Under Leads and Enquiries, click the Assign icon to distribute inbound leads to your sales executives.'
  },
  {
    id: 'mgr-leads-qualify',
    screen: 'leads-qualified',
    targetId: 'tour-lead-status-badge',
    role: 'Sales Manager',
    title: '5. Monitor Lead Qualification',
    description:
      'Track how your team moves leads from NEW through CONTACTED and INTERESTED toward closing.',
    voiceText:
      'Step 5. Monitor lead status progression across your team from New to Contacted and Interested.'
  },
  {
    id: 'mgr-followups',
    screen: 'followups',
    targetId: 'tour-followup-complete',
    role: 'Sales Manager',
    title: '6. Oversee Team Follow-Ups',
    description:
      'Check Upcoming and Overdue client touchpoints across your sales team so no opportunity goes cold.',
    voiceText:
      'Step 6. Track upcoming and overdue team follow-ups to ensure every prospect gets timely contact.'
  },
  {
    id: 'mgr-deals',
    screen: 'deals',
    targetId: 'tour-deals-summary',
    role: 'Sales Manager',
    title: '7. Team Revenue & Deals Pipeline',
    description:
      'Review won contracts converted by your sales executives alongside active deals in negotiation.',
    voiceText:
      'Step 7. In Deals and Sales, monitor closed won revenue and active negotiations across your team.'
  },
  {
    id: 'mgr-projects-init',
    screen: 'projects-start',
    targetId: 'tour-project-team',
    role: 'Sales Manager',
    title: '8. Launch Projects & Assign Delivery Teams',
    description:
      'Click New Project to turn won deals into active delivery projects and assign the engineering squad.',
    voiceText:
      'Step 8. Under Customer Projects, initialize new projects from won deals and assign the delivery team.'
  },
  {
    id: 'mgr-projects-milestone',
    screen: 'projects-complete',
    targetId: 'tour-project-progress',
    role: 'Sales Manager',
    title: '9. Post Milestones & Sync to Customers',
    description:
      'Log sprint milestones from 0% to 100% COMPLETED so clients see real-time progress in their portal.',
    voiceText:
      'Step 9. Post sprint milestone updates to advance completion to 100 percent and keep customers informed live.'
  },
  {
    id: 'mgr-reports',
    screen: 'reports-admin',
    targetId: 'tour-export-pdf-btn',
    role: 'Sales Manager',
    title: '10. Team Analytics & PDF Sales Reports',
    description:
      'Analyze conversion rates, rep performance, and export branded Inzovate PDF sales reports for leadership.',
    voiceText:
      'Step 10. Open Reports and Analytics to review conversion rates and export official PDF sales reports.'
  }
];

export const SALES_TUTORIAL_STEPS = [
  {
    id: 'sales-login',
    screen: 'login',
    targetId: 'tour-login-card',
    role: 'Sales Executive',
    title: '1. Sales Executive Portal Login',
    description:
      'Sign in with your @inzovate.com sales credentials to access your personal pipeline, leads, and follow-up schedule.',
    voiceText:
      'Step 1. Sales Executives sign in here to manage assigned leads, follow-ups, and deal conversions.'
  },
  {
    id: 'sales-dashboard',
    screen: 'dashboard',
    targetId: 'tour-dashboard-kpis',
    role: 'Sales Executive',
    title: '2. Personal Sales Performance Dashboard',
    description:
      'Track your assigned customers, assigned leads, personal won revenue, and upcoming follow-up tasks at a glance.',
    voiceText:
      'Step 2. Your dashboard shows your assigned customers, active leads, personal sales won, and pending follow-ups.'
  },
  {
    id: 'sales-customers',
    screen: 'customers',
    targetId: 'tour-customers-table',
    role: 'Sales Executive',
    title: '3. Manage Your Assigned Customers',
    description:
      'View client contact details, company profiles, and add new customer records you bring in.',
    voiceText:
      'Step 3. Under Customers, view client contact details and maintain records for the accounts you manage.'
  },
  {
    id: 'sales-leads-create',
    screen: 'leads-new',
    targetId: 'tour-leads-inbound',
    role: 'Sales Executive',
    title: '4. Capture & Review Assigned Leads',
    description:
      'See leads assigned to you by your Sales Manager or add new prospects with estimated deal value and service needs.',
    voiceText:
      'Step 4. Under Leads and Enquiries, review leads assigned to you or add new sales opportunities.'
  },
  {
    id: 'sales-leads-qualify',
    screen: 'leads-qualified',
    targetId: 'tour-lead-status-badge',
    role: 'Sales Executive',
    title: '5. Qualify Lead Status',
    description:
      'Click the status badge as you talk with prospects to move leads from NEW to CONTACTED and INTERESTED.',
    voiceText:
      'Step 5. Click the lead status badge to update progress from New to Contacted and Interested.'
  },
  {
    id: 'sales-followups',
    screen: 'followups',
    targetId: 'tour-followup-complete',
    role: 'Sales Executive',
    title: '6. Schedule & Complete Follow-Ups',
    description:
      'Schedule discovery calls and demos, check Upcoming or Overdue tabs, and click Mark Done after each call.',
    voiceText:
      'Step 6. Use Follow-ups to schedule client calls, check overdue tasks, and mark completed calls done.'
  },
  {
    id: 'sales-leads-convert',
    screen: 'leads-qualified',
    targetId: 'tour-lead-convert-btn',
    role: 'Sales Executive',
    title: '7. Convert Qualified Lead to Won Deal',
    description:
      'Once the client agrees, click Convert to automatically create their Customer profile and log a WON Deal.',
    voiceText:
      'Step 7. When a prospect is ready to buy, click Convert to create a Customer account and record a Won Deal.'
  },
  {
    id: 'sales-deals-projects',
    screen: 'projects-complete',
    targetId: 'tour-project-progress',
    role: 'Sales Executive',
    title: '8. Track Won Deals & Project Progress',
    description:
      'View your closed deals under Deals & Sales and stay updated or log milestone notes on active Customer Projects.',
    voiceText:
      'Step 8. Track your closed revenue under Deals and Sales, and monitor or update milestones on active Customer Projects.'
  }
];

export const CUSTOMER_TUTORIAL_STEPS = [
  {
    id: 'cust-login',
    screen: 'cust-login',
    targetId: 'tour-cust-login-card',
    role: 'Customer Portal',
    title: '1. Sign In to Customer Portal',
    description:
      'Clients log in securely at the Customer Portal (or register with their company email) to access projects and service requests.',
    voiceText:
      'Step 1. Welcome to the Inzovate Customer Portal. Sign in with your registered email and password, or register a new client account.'
  },
  {
    id: 'cust-dashboard',
    screen: 'cust-dashboard',
    targetId: 'tour-cust-dashboard-cards',
    role: 'Customer',
    title: '2. Client Workspace Overview',
    description:
      'View your submitted enquiries, active project counts, and direct contact details for your dedicated Inzovate Account Manager.',
    voiceText:
      'Step 2. Your dashboard shows your total enquiries, active projects, and the contact details of your dedicated Account Manager.'
  },
  {
    id: 'cust-enquiries',
    screen: 'cust-enquiries',
    targetId: 'tour-cust-enquiry-btn',
    role: 'Customer',
    title: '3. Submit New Project Enquiries',
    description:
      'Click Submit New Enquiry to share new software requirements, estimated budget, and scope directly with our sales team.',
    voiceText:
      'Step 3. Under My Enquiries, you can submit new project requirements and budgets directly to the Inzovate team and track their status.'
  },
  {
    id: 'cust-projects',
    screen: 'cust-projects',
    targetId: 'tour-cust-project-progress',
    role: 'Customer',
    title: '4. Track Live Project Milestones',
    description:
      'Watch your live completion percentage bar and read chronological Sprint Updates posted by your assigned engineering team.',
    voiceText:
      'Step 4. Under My Projects, you can monitor your real-time completion progress bar and read every sprint milestone update posted by your engineering team.'
  },
  {
    id: 'cust-profile',
    screen: 'cust-profile',
    targetId: 'tour-cust-security-card',
    role: 'Customer',
    title: '5. Profile & Password Security',
    description:
      'Keep your company name, phone, and address updated, and change your login password anytime under Account Security.',
    voiceText:
      'Step 5. Under My Profile, you can keep your contact details current and update your login password anytime.'
  }
];

export const TUTORIAL_CONFIG = {
  admin: {
    label: 'Admin CRM Tour',
    steps: ADMIN_TUTORIAL_STEPS
  },
  manager: {
    label: 'Sales Manager Tour',
    steps: MANAGER_TUTORIAL_STEPS
  },
  sales: {
    label: 'Sales Executive Tour',
    steps: SALES_TUTORIAL_STEPS
  },
  customer: {
    label: 'Customer Portal Tour',
    steps: CUSTOMER_TUTORIAL_STEPS
  }
};
