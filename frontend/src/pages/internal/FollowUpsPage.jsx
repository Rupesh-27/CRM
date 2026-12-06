import React, { useState, useEffect } from 'react';
import api from '../../api/axios';
import { StatusBadge } from '../../components/StatusBadge';
import { Modal } from '../../components/Modal';
import { CalendarCheck, Plus, CheckCircle2, Clock, AlertTriangle, Calendar, AlertCircle } from 'lucide-react';

export const FollowUpsPage = () => {
  const [followUps, setFollowUps] = useState([]);
  const [tab, setTab] = useState('ALL'); // ALL, UPCOMING, OVERDUE
  const [loading, setLoading] = useState(true);
  const [customers, setCustomers] = useState([]);
  const [leads, setLeads] = useState([]);
  const [isModalOpen, setIsModalOpen] = useState(false);
  const [isCompleteOpen, setIsCompleteOpen] = useState(false);
  const [selectedFollowUp, setSelectedFollowUp] = useState(null);
  const [completionNotes, setCompletionNotes] = useState('');
  const [formData, setFormData] = useState({
    title: '',
    scheduledDate: '',
    scheduledTime: '10:00',
    notes: '',
    leadId: '',
    customerId: ''
  });
  const [formError, setFormError] = useState('');
  const [submitting, setSubmitting] = useState(false);

  const fetchFollowUps = async () => {
    try {
      setLoading(true);
      let endpoint = '/followups';
      if (tab === 'UPCOMING') endpoint = '/followups/upcoming';
      else if (tab === 'OVERDUE') endpoint = '/followups/overdue';

      const res = await api.get(endpoint);
      setFollowUps(res.data.data || []);
    } catch (err) {
      console.error(err);
    } finally {
      setLoading(false);
    }
  };

  const fetchDropdowns = async () => {
    try {
      const [cRes, lRes] = await Promise.all([api.get('/customers'), api.get('/leads')]);
      setCustomers(cRes.data.data || []);
      setLeads(lRes.data.data || []);
    } catch (e) {
      console.error(e);
    }
  };

  useEffect(() => {
    fetchFollowUps();
  }, [tab]);

  useEffect(() => {
    fetchDropdowns();
  }, []);

  const openCreateModal = () => {
    setFormData({
      title: '',
      scheduledDate: new Date().toISOString().split('T')[0],
      scheduledTime: '11:00',
      notes: '',
      leadId: '',
      customerId: ''
    });
    setFormError('');
    setIsModalOpen(true);
  };

  const handleCreateSubmit = async (e) => {
    e.preventDefault();
    setFormError('');
    setSubmitting(true);
    try {
      const payload = { ...formData };
      if (payload.customerId === '') payload.customerId = null;
      if (payload.leadId === '') payload.leadId = null;

      await api.post('/followups', payload);
      setIsModalOpen(false);
      fetchFollowUps();
    } catch (err) {
      setFormError(err.response?.data?.message || 'Failed to schedule follow-up');
    } finally {
      setSubmitting(false);
    }
  };

  const openCompleteModal = (f) => {
    setSelectedFollowUp(f);
    setCompletionNotes('');
    setIsCompleteOpen(true);
  };

  const handleCompleteSubmit = async (e) => {
    e.preventDefault();
    setSubmitting(true);
    try {
      await api.patch(`/followups/${selectedFollowUp.id}/complete`, null, {
        params: { notes: completionNotes }
      });
      setIsCompleteOpen(false);
      fetchFollowUps();
    } catch (err) {
      alert(err.response?.data?.message || 'Failed to complete follow-up');
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold text-slate-900 flex items-center gap-2.5">
            <CalendarCheck className="w-6 h-6 text-indigo-600" />
            <span>Follow-up Management</span>
          </h1>
          <p className="text-sm text-slate-500 mt-1">
            Schedule, monitor and complete sales touchpoints, meetings and calls
          </p>
        </div>
        <button
          onClick={openCreateModal}
          className="inline-flex items-center gap-2 px-4 py-2.5 bg-indigo-600 hover:bg-indigo-700 text-white font-semibold rounded-xl text-sm shadow-sm transition"
        >
          <Plus className="w-4 h-4" />
          <span>Schedule Follow-up</span>
        </button>
      </div>

      {/* Tabs */}
      <div className="flex gap-2 border-b border-slate-200 overflow-x-auto">
        <button
          onClick={() => setTab('ALL')}
          className={`pb-3 px-4 text-sm font-semibold border-b-2 whitespace-nowrap flex-shrink-0 transition ${
            tab === 'ALL'
              ? 'border-indigo-600 text-indigo-600'
              : 'border-transparent text-slate-500 hover:text-slate-700'
          }`}
        >
          All Follow-ups
        </button>
        <button
          onClick={() => setTab('UPCOMING')}
          className={`pb-3 px-4 text-sm font-semibold border-b-2 flex items-center gap-1.5 whitespace-nowrap flex-shrink-0 transition ${
            tab === 'UPCOMING'
              ? 'border-indigo-600 text-indigo-600'
              : 'border-transparent text-slate-500 hover:text-slate-700'
          }`}
        >
          <Clock className="w-4 h-4 text-amber-500" />
          <span>Upcoming</span>
        </button>
        <button
          onClick={() => setTab('OVERDUE')}
          className={`pb-3 px-4 text-sm font-semibold border-b-2 flex items-center gap-1.5 whitespace-nowrap flex-shrink-0 transition ${
            tab === 'OVERDUE'
              ? 'border-indigo-600 text-indigo-600'
              : 'border-transparent text-slate-500 hover:text-slate-700'
          }`}
        >
          <AlertTriangle className="w-4 h-4 text-rose-500" />
          <span>Overdue</span>
        </button>
      </div>

      {/* List */}
      <div className="bg-white rounded-2xl border border-slate-200/80 shadow-sm overflow-hidden">
        <div className="overflow-x-auto">
          <table className="w-full text-left text-sm">
            <thead className="bg-slate-50/80 text-xs font-semibold uppercase tracking-wider text-slate-500 border-b border-slate-200">
              <tr>
                <th className="px-6 py-3.5">Subject & Target</th>
                <th className="px-6 py-3.5">Scheduled Date & Time</th>
                <th className="px-6 py-3.5">Assigned To</th>
                <th className="px-6 py-3.5">Status</th>
                <th className="px-6 py-3.5">Notes</th>
                <th className="px-6 py-3.5 text-right">Actions</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-100">
              {loading ? (
                <tr>
                  <td colSpan={6} className="py-12 text-center">
                    <div className="w-6 h-6 border-2 border-indigo-600 border-t-transparent rounded-full animate-spin mx-auto" />
                  </td>
                </tr>
              ) : followUps.length === 0 ? (
                <tr>
                  <td colSpan={6} className="py-12 text-center text-slate-400">
                    No follow-ups in this view.
                  </td>
                </tr>
              ) : (
                followUps.map((f) => (
                  <tr key={f.id} className="hover:bg-slate-50/60 transition">
                    <td className="px-6 py-4">
                      <div className="font-semibold text-slate-900">{f.title}</div>
                      <div className="text-xs text-indigo-600">
                        {f.customerName ? `Client: ${f.customerName}` : f.leadTitle ? `Lead: ${f.leadTitle}` : ''}
                      </div>
                    </td>
                    <td className="px-6 py-4">
                      <div className="text-xs font-semibold text-slate-800 flex items-center gap-1.5">
                        <Calendar className="w-3.5 h-3.5 text-slate-400" />
                        <span>{f.scheduledDate}</span>
                      </div>
                      <div className="text-[11px] text-slate-500">{f.scheduledTime || 'No time set'}</div>
                    </td>
                    <td className="px-6 py-4 text-xs font-medium text-slate-700">
                      {f.assignedToName || 'Unassigned'}
                    </td>
                    <td className="px-6 py-4">
                      <StatusBadge status={f.status} />
                    </td>
                    <td className="px-6 py-4 text-xs text-slate-600 max-w-xs truncate">
                      {f.notes || '-'}
                    </td>
                    <td className="px-6 py-4 text-right">
                      {f.status === 'PENDING' && (
                        <button
                          onClick={() => openCompleteModal(f)}
                          className="inline-flex items-center gap-1 px-3 py-1 bg-emerald-50 text-emerald-700 hover:bg-emerald-100 font-semibold rounded-lg text-xs transition border border-emerald-200"
                        >
                          <CheckCircle2 className="w-3.5 h-3.5" />
                          <span>Mark Done</span>
                        </button>
                      )}
                    </td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>
      </div>

      {/* Modal: Schedule Follow-up */}
      <Modal isOpen={isModalOpen} onClose={() => setIsModalOpen(false)} title="Schedule New Follow-up">
        {formError && (
          <div className="mb-4 p-3 bg-rose-50 border border-rose-200 text-rose-700 text-xs rounded-xl flex items-center gap-2">
            <AlertCircle className="w-4 h-4 flex-shrink-0" />
            <span>{formError}</span>
          </div>
        )}
        <form onSubmit={handleCreateSubmit} className="space-y-4">
          <div>
            <label className="block text-xs font-semibold text-slate-700 uppercase mb-1">
              Title / Reason *
            </label>
            <input
              type="text"
              required
              placeholder="e.g. Discovery Call / Contract Review"
              value={formData.title}
              onChange={(e) => setFormData({ ...formData, title: e.target.value })}
              className="w-full px-3 py-2 bg-slate-50 border border-slate-300 rounded-xl text-sm focus:outline-none focus:ring-2 focus:ring-indigo-500"
            />
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
            <div>
              <label className="block text-xs font-semibold text-slate-700 uppercase mb-1">
                Scheduled Date *
              </label>
              <input
                type="date"
                required
                value={formData.scheduledDate}
                onChange={(e) => setFormData({ ...formData, scheduledDate: e.target.value })}
                className="w-full px-3 py-2 bg-slate-50 border border-slate-300 rounded-xl text-sm focus:outline-none focus:ring-2 focus:ring-indigo-500"
              />
            </div>
            <div>
              <label className="block text-xs font-semibold text-slate-700 uppercase mb-1">
                Scheduled Time
              </label>
              <input
                type="time"
                value={formData.scheduledTime}
                onChange={(e) => setFormData({ ...formData, scheduledTime: e.target.value })}
                className="w-full px-3 py-2 bg-slate-50 border border-slate-300 rounded-xl text-sm focus:outline-none focus:ring-2 focus:ring-indigo-500"
              />
            </div>
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
            <div>
              <label className="block text-xs font-semibold text-slate-700 uppercase mb-1">
                Related Lead
              </label>
              <select
                value={formData.leadId}
                onChange={(e) => setFormData({ ...formData, leadId: e.target.value })}
                className="w-full px-3 py-2 bg-slate-50 border border-slate-300 rounded-xl text-sm focus:outline-none focus:ring-2 focus:ring-indigo-500"
              >
                <option value="">-- None / General --</option>
                {leads.map((l) => (
                  <option key={l.id} value={l.id}>
                    {l.title} ({l.contactName || l.contactEmail})
                  </option>
                ))}
              </select>
            </div>
            <div>
              <label className="block text-xs font-semibold text-slate-700 uppercase mb-1">
                Related Customer
              </label>
              <select
                value={formData.customerId}
                onChange={(e) => setFormData({ ...formData, customerId: e.target.value })}
                className="w-full px-3 py-2 bg-slate-50 border border-slate-300 rounded-xl text-sm focus:outline-none focus:ring-2 focus:ring-indigo-500"
              >
                <option value="">-- None / General --</option>
                {customers.map((c) => (
                  <option key={c.id} value={c.id}>
                    {c.fullName} ({c.companyName || c.email})
                  </option>
                ))}
              </select>
            </div>
          </div>

          <div>
            <label className="block text-xs font-semibold text-slate-700 uppercase mb-1">
              Agenda & Notes
            </label>
            <textarea
              rows={3}
              placeholder="Topics to discuss or preparations needed..."
              value={formData.notes}
              onChange={(e) => setFormData({ ...formData, notes: e.target.value })}
              className="w-full px-3 py-2 bg-slate-50 border border-slate-300 rounded-xl text-sm focus:outline-none focus:ring-2 focus:ring-indigo-500"
            />
          </div>

          <div className="flex justify-end gap-2 pt-3 border-t border-slate-100">
            <button
              type="button"
              onClick={() => setIsModalOpen(false)}
              className="px-4 py-2 border border-slate-300 text-slate-700 font-semibold rounded-xl text-xs hover:bg-slate-50"
            >
              Cancel
            </button>
            <button
              type="submit"
              disabled={submitting}
              className="px-4 py-2 bg-indigo-600 hover:bg-indigo-700 text-white font-semibold rounded-xl text-xs shadow-sm disabled:opacity-50"
            >
              {submitting ? 'Scheduling...' : 'Schedule Follow-up'}
            </button>
          </div>
        </form>
      </Modal>

      {/* Modal: Mark Complete */}
      <Modal isOpen={isCompleteOpen} onClose={() => setIsCompleteOpen(false)} title="Mark Follow-up as Completed">
        <form onSubmit={handleCompleteSubmit} className="space-y-4">
          <p className="text-sm text-slate-600">
            Completing: <strong className="text-slate-900">{selectedFollowUp?.title}</strong>
          </p>
          <div>
            <label className="block text-xs font-semibold text-slate-700 uppercase mb-1">
              Call / Meeting Outcome Notes
            </label>
            <textarea
              rows={3}
              placeholder="Summarize key takeaways, agreements or next actions..."
              value={completionNotes}
              onChange={(e) => setCompletionNotes(e.target.value)}
              className="w-full px-3 py-2 bg-slate-50 border border-slate-300 rounded-xl text-sm focus:outline-none focus:ring-2 focus:ring-indigo-500"
            />
          </div>
          <div className="flex justify-end gap-2 pt-3 border-t border-slate-100">
            <button
              type="button"
              onClick={() => setIsCompleteOpen(false)}
              className="px-4 py-2 border border-slate-300 text-slate-700 font-semibold rounded-xl text-xs hover:bg-slate-50"
            >
              Cancel
            </button>
            <button
              type="submit"
              disabled={submitting}
              className="px-4 py-2 bg-emerald-600 hover:bg-emerald-700 text-white font-semibold rounded-xl text-xs shadow-sm disabled:opacity-50"
            >
              {submitting ? 'Saving...' : 'Confirm Completion'}
            </button>
          </div>
        </form>
      </Modal>
    </div>
  );
};
