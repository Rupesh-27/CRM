import React, { useState, useEffect } from 'react';
import api from '../../api/axios';
import { BarChart3, TrendingUp, Users, Target, BadgeDollarSign, PieChart, Download } from 'lucide-react';

export const ReportsPage = () => {
  const [salesReport, setSalesReport] = useState(null);
  const [leadReport, setLeadReport] = useState(null);
  const [customerReport, setCustomerReport] = useState(null);
  const [loading, setLoading] = useState(true);
  const [downloading, setDownloading] = useState(false);

  useEffect(() => {
    const fetchReports = async () => {
      try {
        setLoading(true);
        const [sRes, lRes, cRes] = await Promise.all([
          api.get('/reports/sales'),
          api.get('/reports/leads'),
          api.get('/reports/customers')
        ]);
        setSalesReport(sRes.data.data);
        setLeadReport(lRes.data.data);
        setCustomerReport(cRes.data.data);
      } catch (err) {
        console.error(err);
      } finally {
        setLoading(false);
      }
    };
    fetchReports();
  }, []);

  const handleExportPdf = async () => {
    try {
      setDownloading(true);
      const response = await api.get('/reports/sales/pdf', {
        responseType: 'blob'
      });
      const blob = new Blob([response.data], { type: 'application/pdf' });
      const url = window.URL.createObjectURL(blob);
      const a = document.createElement('a');
      a.href = url;
      a.download = 'Inzovate_Sales_Report.pdf';
      document.body.appendChild(a);
      a.click();
      window.URL.revokeObjectURL(url);
      document.body.removeChild(a);
    } catch (err) {
      console.error('Failed to export PDF report', err);
      alert('Failed to download sales report PDF.');
    } finally {
      setDownloading(false);
    }
  };

  if (loading) {
    return (
      <div className="flex items-center justify-center h-64">
        <div className="w-8 h-8 border-4 border-indigo-600 border-t-transparent rounded-full animate-spin" />
      </div>
    );
  }

  return (
    <div className="space-y-8">
      {/* Header */}
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold text-slate-900 flex items-center gap-2.5">
            <BarChart3 className="w-6 h-6 text-indigo-600" />
            <span>CRM Analytics & Sales Reports</span>
          </h1>
          <p className="text-sm text-slate-500 mt-1">
            Performance metrics, pipeline conversion analytics and representative contributions
          </p>
        </div>
        <button
          onClick={handleExportPdf}
          disabled={downloading}
          className="inline-flex items-center gap-2 px-4 py-2.5 bg-gradient-to-r from-sky-500 via-sky-600 to-blue-600 hover:from-sky-400 hover:to-blue-500 text-white font-medium text-sm rounded-xl shadow-md shadow-sky-500/25 transition disabled:opacity-50"
        >
          <Download className="w-4 h-4" />
          <span>{downloading ? 'Generating PDF...' : 'Export PDF Report'}</span>
        </button>
      </div>

      {/* KPI Highlight row */}
      <div className="grid grid-cols-1 sm:grid-cols-3 gap-5">
        <div className="bg-white rounded-2xl border border-slate-200/80 p-6 shadow-sm">
          <div className="flex items-center justify-between">
            <span className="text-xs font-semibold text-slate-400 uppercase">Total Revenue Won</span>
            <BadgeDollarSign className="w-5 h-5 text-emerald-600" />
          </div>
          <div className="text-3xl font-extrabold text-slate-900 mt-2">
            ${Number(salesReport?.totalSalesWon || 0).toLocaleString()}
          </div>
          <div className="text-xs text-slate-500 mt-1">
            Across {salesReport?.totalWonDeals || 0} successfully closed deals
          </div>
        </div>

        <div className="bg-white rounded-2xl border border-slate-200/80 p-6 shadow-sm">
          <div className="flex items-center justify-between">
            <span className="text-xs font-semibold text-slate-400 uppercase">Opportunity Conversion Rate</span>
            <TrendingUp className="w-5 h-5 text-indigo-600" />
          </div>
          <div className="text-3xl font-extrabold text-indigo-600 mt-2">
            {leadReport?.conversionRate?.toFixed(1) || 0}%
          </div>
          <div className="text-xs text-slate-500 mt-1">
            {leadReport?.convertedLeads} converted out of {leadReport?.totalLeads} total leads
          </div>
        </div>

        <div className="bg-white rounded-2xl border border-slate-200/80 p-6 shadow-sm">
          <div className="flex items-center justify-between">
            <span className="text-xs font-semibold text-slate-400 uppercase">Customer Retention</span>
            <Users className="w-5 h-5 text-purple-600" />
          </div>
          <div className="text-3xl font-extrabold text-slate-900 mt-2">
            {customerReport?.activeCustomers || 0}
          </div>
          <div className="text-xs text-slate-500 mt-1">
            Active client accounts ({customerReport?.inactiveCustomers || 0} inactive)
          </div>
        </div>
      </div>

      {/* Sales By Executive & Lead Distribution */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-8">
        {/* Sales by Rep */}
        <div className="bg-white rounded-2xl border border-slate-200/80 p-6 shadow-sm">
          <h2 className="text-base font-bold text-slate-900 mb-4 flex items-center gap-2">
            <BadgeDollarSign className="w-5 h-5 text-indigo-600" />
            <span>Sales Performance by Executive</span>
          </h2>

          <div className="space-y-4">
            {salesReport?.salesByExecutive &&
              Object.entries(salesReport.salesByExecutive).map(([execName, amount]) => {
                const total = salesReport.totalSalesWon > 0 ? salesReport.totalSalesWon : 1;
                const pct = Math.min(100, Math.round((amount / total) * 100));

                return (
                  <div key={execName} className="space-y-1">
                    <div className="flex justify-between text-xs font-semibold">
                      <span className="text-slate-800">{execName}</span>
                      <span className="text-emerald-700">${Number(amount).toLocaleString()} ({pct}%)</span>
                    </div>
                    <div className="w-full bg-slate-100 rounded-full h-2 overflow-hidden">
                      <div className="bg-emerald-500 h-2 rounded-full" style={{ width: `${pct}%` }} />
                    </div>
                  </div>
                );
              })}
            {(!salesReport?.salesByExecutive || Object.keys(salesReport.salesByExecutive).length === 0) && (
              <p className="text-xs text-slate-400 py-4 text-center">No won deals logged yet.</p>
            )}
          </div>
        </div>

        {/* Leads by Source */}
        <div className="bg-white rounded-2xl border border-slate-200/80 p-6 shadow-sm">
          <h2 className="text-base font-bold text-slate-900 mb-4 flex items-center gap-2">
            <Target className="w-5 h-5 text-indigo-600" />
            <span>Lead Acquisition Sources</span>
          </h2>

          <div className="space-y-3">
            {leadReport?.leadsBySource &&
              Object.entries(leadReport.leadsBySource).map(([source, count]) => {
                const total = leadReport.totalLeads > 0 ? leadReport.totalLeads : 1;
                const pct = Math.round((count / total) * 100);

                return (
                  <div key={source} className="flex items-center justify-between p-3 bg-slate-50 rounded-xl border border-slate-100 text-xs">
                    <span className="font-semibold text-slate-800">{source}</span>
                    <span className="font-bold text-indigo-600 bg-white px-2.5 py-1 rounded-lg border border-slate-200">
                      {count} leads ({pct}%)
                    </span>
                  </div>
                );
              })}
            {(!leadReport?.leadsBySource || Object.keys(leadReport.leadsBySource).length === 0) && (
              <p className="text-xs text-slate-400 py-4 text-center">No lead sources recorded yet.</p>
            )}
          </div>
        </div>
      </div>
    </div>
  );
};
