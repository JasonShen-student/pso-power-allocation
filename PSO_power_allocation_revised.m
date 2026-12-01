function results = PSO_power_allocation_revised()
% Revision prepared after the internship; not the original submitted code.
% Executed in MATLAB R2020a on 2026-11-14. All power calculations use watts.
% Pmax = 20 W; unit clarification confirmed by the applicant.
K = 10; Pmax = 20; noise = 1e-10;
M = 50; T = 200; c1 = 2; c2 = 2;
vmax = 0.1 * Pmax; repeats = 30;
rng(2026, 'twister');
h = 0.5 + rand(1, K); % Fixed normalized power gains; not a 10-km cell model.
rate = @(p) sum(log2(1 + p .* h / noise), 2);
equalPower = Pmax / K * ones(1, K);
equalRate = rate(equalPower);
results = struct();
results.config = struct('K',K,'Pmax_W',Pmax,'noise_W',noise,...
    'M',M,'T',T,'c1',c1,'c2',c2,'repeats',repeats);
results.h = h;
results.equal_power_W = equalPower;
results.equal_rate_sum = equalRate;
results.pso_rate = zeros(repeats,1);
results.pso_power_W = zeros(repeats,K);
results.iterations = zeros(repeats,1);
results.runtime_seconds = zeros(repeats,1);
results.history = cell(repeats,1);
for run = 1:repeats
    rng(1000 + run, 'twister');
    x = rand(M,K);
    for j=1:M, x(j,:) = repair(x(j,:),Pmax); end
    v = (2*rand(M,K)-1) * 0.1*vmax;
    pbest = x; pf = rate(x);
    [best,idx] = max(pf); gbest = pbest(idx,:);
    hist = zeros(T+1,1); hist(1) = best;
    clockStart = tic;
    for t=1:T
        w = 0.9 - 0.5*(t-1)/(T-1);
        v = w*v + c1*rand(M,K).*(pbest-x) ...
            + c2*rand(M,K).*(repmat(gbest,M,1)-x);
        v = min(max(v,-vmax),vmax);
        x = x+v;
        for j=1:M, x(j,:) = repair(x(j,:),Pmax); end
        f = rate(x);
        improved = f>pf;
        pbest(improved,:) = x(improved,:); pf(improved)=f(improved);
        [best,idx]=max(pf); gbest=pbest(idx,:);
        hist(t+1)=best;
        % Stagnation rule, NOT proof of global optimality.
        if t>=40
            older=hist(t+1-20);
            if best-older <= 1e-6*max(1,abs(older)), break; end
        end
    end
    results.runtime_seconds(run)=toc(clockStart);
    assert(all(isfinite(gbest)) && all(gbest>=0));
    assert(abs(sum(gbest)-Pmax)<=1e-10*max(1,Pmax));
    results.pso_rate(run)=rate(gbest);
    results.pso_power_W(run,:)=gbest;
    results.iterations(run)=t;
    results.history{run}=hist(1:t+1);
end
% Deterministic reference only if Optimization Toolbox is available.
% Do not report it as a certified optimum without inspecting exit status.
results.fmincon = struct('available',false,'reason','Function or license unavailable');
if exist('fmincon','file')==2
    try
        options=optimoptions('fmincon','Display','off','Algorithm','sqp');
        [p,negR,flag,output]=fmincon(@(p)-rate(p),equalPower,...
            ones(1,K),Pmax,[],[],zeros(1,K),Pmax*ones(1,K),[],options);
        results.fmincon=struct('available',true,'power_W',p,...
            'rate_sum',-negR,'exitflag',flag,'output',output);
    catch ME
        results.fmincon=struct('available',false,'reason',ME.message);
    end
end
fprintf('Equal allocation: %.8f\n',equalRate);
fprintf('PSO mean +/- std: %.8f +/- %.8f\n',...
    mean(results.pso_rate),std(results.pso_rate));
fprintf('PSO best: %.8f\n',max(results.pso_rate));
save('PSO_revised_results.mat','results');
figure;plot(0:numel(results.history{1})-1,results.history{1});
xlabel('Iteration');ylabel('Sum of per-user spectral efficiencies');grid on;
end

function p=repair(p,Pmax)
p=max(p,0);
s=sum(p);
if s<=0
    p=ones(size(p))*Pmax/numel(p);
else
    p=p*(Pmax/s);
end
end
