export const EMPLOYEE_TUTORIAL_STEPS = [
  {
    id: 'emp-login',
    screen: 'login',
    targetId: 'tour-login-card',
    role: 'All Staff Roles',
    title: '1. Internal Staff Portal Login',
    description:
      'Employees sign in with their @inzovate.com work email and password. Checking Remember Me keeps you signed in for 30 days.',
    voiceText:
      'Step 1. Employees sign in at the internal portal using their Inzovate work email and password. You can also check Remember Me to stay signed in.'
  },
  {
    id: 'emp-dashboard',
    screen: 'dashboard',
    targetId: 'tour-dashboard-kpis',
    role: 'Admin / Manager / Sales',
    title: '2. Role-Based Command Dashboard',
    description:
      'Each role sees live KPIs tailored to their work: Total Customers, Active Leads, Closed Sales Value, and Pending Follow-ups.',
    voiceText:
      'Step 2. After signing in, the dashboard displays live performance metrics tailored to your role, including customers, leads, revenue won, and pending follow-ups.'
  },
  {
    id: 'emp-customers',
    screen: 'customers',
    targetId: 'tour-customers-table',
    role: 'Sales & Management',
    title: '3. Customer Directory Management',
    description:
      'View all active client accounts, search by company or email, assign account representatives, or safely deactivate old records.',
    voiceText:
      'Step 3. In the Customers section, staff can search client accounts, check assigned representatives, and add or update customer profiles.'
  },
  {
    id: 'emp-leads-create',
    screen: 'leads-new',
    targetId: 'tour-leads-inbound',
    role: 'Sales & Inbound Portal',
    title: '4. Capture & Inbound Leads',
    description:
      'New opportunities come in from the Customer Portal or are added directly by staff with estimated deal value and service scope.',
    voiceText:
      'Step 4. Prospective clients appear under Leads and Enquiries, whether added manually by sales or submitted directly from the Customer Portal.'
  },
  {
    id: 'emp-leads-assign',
    screen: 'leads-new',
    targetId: 'tour-lead-assign-btn',
    role: 'Sales Manager',
    title: '5. Manager Assigns Lead to Executive',
    description:
      'A Sales Manager assigns inbound unassigned leads to a specific Sales Executive so every client receives immediate attention.',
    voiceText:
      'Step 5. The Sales Manager clicks the Assign icon to route each new lead to a Sales Executive on the team.'
  },
  {
    id: 'emp-leads-qualify',
    screen: 'leads-qualified',
    targetId: 'tour-lead-status-badge',
    role: 'Sales Executive',
    title: '6. Lead Status Qualification',
    description:
      'Sales Executives contact the prospect and advance the lead status step-by-step: NEW to CONTACTED to INTERESTED.',
    voiceText:
      'Step 6. As conversations progress, the Sales Executive updates the lead status from New, to Contacted, to Interested.'
  },
  {
    id: 'emp-followups',
    screen: 'followups',
    targetId: 'tour-followup-complete',
    role: 'Sales Executive',
    title: '7. Follow-Ups & Reminders',
    description:
      'Schedule calls and demos, filter Upcoming or Overdue touchpoints, and click Mark Done once the client meeting finishes.',
    voiceText:
      'Step 7. In Follow-ups, reps schedule client calls, monitor upcoming or overdue tasks, and mark meetings complete with resolution notes.'
  },
  {
    id: 'emp-leads-convert',
    screen: 'leads-qualified',
    targetId: 'tour-lead-convert-btn',
    role: 'Sales Executive',
    title: '8. Convert Lead to Won Deal',
    description:
      'Clicking Convert automatically marks the lead CONVERTED, creates the verified Customer account, and logs a WON Deal.',
    voiceText:
      'Step 8. Once the client approves the proposal, clicking Convert automatically creates the Customer record and records a Won Deal.'
  },
  {
    id: 'emp-deals',
    screen: 'deals',
    targetId: 'tour-deals-summary',
    role: 'Sales & Management',
    title: '9. Sales Pipeline & Revenue Tracking',
    description:
      'Every converted deal flows into Deals and Sales, updating total converted revenue and active contract pipelines in real time.',
    voiceText:
      'Step 9. Converted opportunities appear in Deals and Sales, updating company-wide revenue and closed contract totals immediately.'
  },
  {
    id: 'emp-projects-init',
    screen: 'projects-start',
    targetId: 'tour-project-team',
    role: 'Sales Manager',
    title: '10. Initialize Project & Assign Team',
    description:
      'The Manager creates an engineering project linked to the customer and deal, sets target dates, and assigns the delivery team.',
    voiceText:
      'Step 10. Next, the Manager launches a Customer Project linked to the deal and assigns the engineering delivery squad.'
  },
  {
    id: 'emp-projects-milestone',
    screen: 'projects-complete',
    targetId: 'tour-project-progress',
    role: 'Manager / Delivery Lead',
    title: '11. Milestone Progress (0% to 100%)',
    description:
      'Posting sprint milestones updates the progress bar to 100% COMPLETED and syncs live to the client in the Customer Portal.',
    voiceText:
      'Step 11. As engineering finishes sprints, posting progress updates moves the bar to 100 percent Completed and notifies the customer live.'
  },
  {
    id: 'emp-reports-admin',
    screen: 'reports-admin',
    targetId: 'tour-export-pdf-btn',
    role: 'Administrator & Manager',
    title: '12. PDF Reports & Employee Access',
    description:
      'Managers and Admins export branded Inzovate PDF sales reports, while Admins also manage employee accounts and password resets.',
    voiceText:
      'Step 12. Finally, Managers and Admins download official PDF sales reports, and Admins control employee accounts and password resets. That completes the end-to-end CRM workflow.'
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
