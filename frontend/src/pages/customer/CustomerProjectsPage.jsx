import React, { useState, useEffect } from 'react';
import api from '../../api/axios';
import { StatusBadge } from '../../components/StatusBadge';
import { FolderGit2, CheckCircle2, Clock, Calendar } from 'lucide-react';

export const CustomerProjectsPage = () => {
  const [projects, setProjects] = useState([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const fetchProjects = async () => {
      try {
        setLoading(true);
        const res = await api.get('/customer/projects');
        setProjects(res.data.data || []);
      } catch (err) {
        console.error(err);
      } finally {
        setLoading(false);
      }
    };
    fetchProjects();
  }, []);

  return (
    <div className="space-y-6">
      {/* Header */}
      <div>
        <h1 className="text-2xl font-bold text-slate-900 flex items-center gap-2.5">
          <FolderGit2 className="w-6 h-6 text-indigo-600" />
          <span>My Projects & Delivery Milestones</span>
        </h1>
        <p className="text-sm text-slate-500 mt-1">
          Monitor current progress, sprint accomplishments and upcoming release dates
        </p>
      </div>

      {/* Projects List */}
      <div className="space-y-6">
        {loading ? (
          <div className="py-12 text-center">
            <div className="w-6 h-6 border-2 border-indigo-600 border-t-transparent rounded-full animate-spin mx-auto" />
          </div>
        ) : projects.length === 0 ? (
          <div className="p-8 text-center text-slate-400 bg-white rounded-2xl border border-slate-200">
            No projects currently active under your account.
          </div>
        ) : (
          projects.map((project) => (
            <div key={project.id} className="bg-white rounded-2xl border border-slate-200/80 p-6 sm:p-8 shadow-sm">
              <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3 mb-4">
                <div>
                  <h3 className="text-xl font-bold text-slate-900">{project.name}</h3>
                  <div className="text-xs text-slate-500 mt-0.5">
                    Assigned Engineering Unit: <span className="text-slate-800 font-medium">{project.assignedTeam || 'Core Squad'}</span>
                  </div>
                </div>
                <StatusBadge status={project.status} />
              </div>

              <p className="text-sm text-slate-600 mb-6">{project.description}</p>

              {/* Progress bar */}
              <div className="space-y-2 mb-6 bg-slate-50 p-4 rounded-xl border border-slate-100">
                <div className="flex justify-between text-xs font-semibold">
                  <span className="text-slate-700">Project Completion</span>
                  <span className="text-indigo-600 font-bold">{project.progressPercentage}%</span>
                </div>
                <div className="w-full bg-slate-200 rounded-full h-3 overflow-hidden">
                  <div
                    className="bg-indigo-600 h-3 rounded-full transition-all duration-500"
                    style={{ width: `${project.progressPercentage}%` }}
                  />
                </div>
                <div className="flex justify-between text-[11px] text-slate-400 pt-1">
                  <span>Start Date: {project.startDate || 'Immediate'}</span>
                  <span>Target Date: {project.expectedCompletionDate || 'Open'}</span>
                </div>
              </div>

              {/* Milestone Updates */}
              <div>
                <h4 className="text-xs font-bold uppercase tracking-wider text-slate-500 mb-3">
                  Sprint Updates & Accomplishments
                </h4>
                {project.updates && project.updates.length > 0 ? (
                  <div className="space-y-3">
                    {project.updates.map((update) => (
                      <div
                        key={update.id}
                        className="p-4 rounded-xl border border-slate-100 bg-white shadow-xs flex items-start gap-3"
                      >
                        <div className="p-1.5 bg-emerald-50 text-emerald-600 rounded-lg flex-shrink-0 mt-0.5">
                          <CheckCircle2 className="w-4 h-4" />
                        </div>
                        <div className="flex-1">
                          <div className="flex items-center justify-between">
                            <span className="font-semibold text-slate-900 text-sm">{update.title}</span>
                            <span className="text-[11px] text-slate-400">
                              {update.createdAt ? new Date(update.createdAt).toLocaleDateString() : ''}
                            </span>
                          </div>
                          <p className="text-xs text-slate-600 mt-1">{update.description}</p>
                          {update.updatedByName && (
                            <div className="text-[11px] text-slate-400 mt-1">Logged by: {update.updatedByName}</div>
                          )}
                        </div>
                      </div>
                    ))}
                  </div>
                ) : (
                  <p className="text-xs text-slate-400 italic">No milestone updates posted yet.</p>
                )}
              </div>
            </div>
          ))
        )}
      </div>
    </div>
  );
};
