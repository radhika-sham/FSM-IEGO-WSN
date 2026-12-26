function run_optimizer(name, ev, dim, opt)
%RUN_OPTIMIZER Start one optimization method. The result is stored in ev.
%   All methods use the same uniform random start in [0,1], population size,
%   evaluation budget and boundary handling.
switch upper(name)
    case 'EGO',      opt_ego(ev, dim, opt, false, false);
    case 'IEGO',     opt_ego(ev, dim, opt, true,  false);
    case 'FSM-IEGO', opt_ego(ev, dim, opt, true,  true);
    case 'SSA',      opt_ssa(ev, dim, opt);
    case 'GWO',      opt_gwo(ev, dim, opt);
    case 'WOA',      opt_woa(ev, dim, opt);
    case 'EEFO',     opt_eefo(ev, dim, opt);
    otherwise
        error('run_optimizer:name', 'Unknown method: %s', name);
end
end
