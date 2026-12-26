classdef Evaluator < handle
    %EVALUATOR Counts fitness evaluations and keeps the best solution.
    %   Every method uses this class, so all of them get the same budget.
    properties
        fun
        maxFE
        n = 0
        bestF = Inf
        bestX = []
        curveFE            % best fitness after each evaluation
        curveIt            % best fitness after each iteration
        nIt = 0
        track = true       % false while FSM trial points are evaluated
    end
    methods
        function ev = Evaluator(fun, opt)
            ev.fun = fun;
            ev.maxFE = opt.maxFE;
            ev.curveFE = nan(1, opt.maxFE);
            ev.curveIt = nan(1, opt.Tmax);
        end
        function k = left(ev)
            k = ev.maxFE - ev.n;
        end
        function f = eval(ev, x)
            %EVAL Fitness of x. Returns Inf when the budget is finished.
            if ev.n >= ev.maxFE
                f = Inf;
                return
            end
            f = ev.fun(x);
            ev.n = ev.n + 1;
            if ev.track && f < ev.bestF
                ev.bestF = f;
                ev.bestX = x;
            end
            ev.curveFE(ev.n) = ev.bestF;
        end
        function f = evalAll(ev, X)
            f = inf(size(X, 1), 1);
            for i = 1:size(X, 1)
                f(i) = ev.eval(X(i, :));
            end
        end
        function mark(ev)
            %MARK Close one iteration.
            ev.nIt = ev.nIt + 1;
            ev.curveIt(ev.nIt) = ev.bestF;
        end
        function c = iterationCurve(ev)
            %ITERATIONCURVE Best fitness for each iteration. Iterations that were
            %   not reached within the budget keep the last value.
            c = ev.curveIt;
            c(ev.nIt+1:end) = ev.bestF;
        end
    end
end
