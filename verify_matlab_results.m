load('PSO_revised_results.mat','results');
h=results.h;P=results.config.Pmax_W;noise=results.config.noise_W;
lo=0;hi=P+max(noise./h);
for j=1:100
    mu=(lo+hi)/2;
    p=max(0,mu-noise./h);
    if sum(p)>P,hi=mu;else,lo=mu;end
end
p_ref=max(0,(lo+hi)/2-noise./h);
ref=sum(log2(1+p_ref.*h/noise));
fid=fopen('PSO_MATLAB_验证摘要.txt','w');
fprintf(fid,'MATLAB R2020a direct execution, 30 PSO runs\n');
fprintf(fid,'Pmax_W=%.8f, noise_W=%.3g\n',P,noise);
fprintf(fid,'Gains: ');fprintf(fid,'%.12f ',h);fprintf(fid,'\n');
fprintf(fid,'Equal allocation objective=%.10f\n',results.equal_rate_sum);
fprintf(fid,'PSO mean=%.10f\n',mean(results.pso_rate));
fprintf(fid,'PSO sample std=%.10f\n',std(results.pso_rate));
fprintf(fid,'PSO best=%.10f\n',max(results.pso_rate));
fprintf(fid,'Analytic reference=%.10f\n',ref);
fprintf(fid,'Best gap=%.10g\n',ref-max(results.pso_rate));
fprintf(fid,'Max power error W=%.12g\n',max(abs(sum(results.pso_power_W,2)-P)));
fprintf(fid,'Iteration mean=%.4f, min=%d, max=%d\n',mean(results.iterations),min(results.iterations),max(results.iterations));
fprintf(fid,'fmincon available=%d\n',results.fmincon.available);
if ~results.fmincon.available
    fprintf(fid,'Reason: Optimization Toolbox license unavailable at runtime.\n');
end
fclose(fid);
writematrix([(1:numel(results.pso_rate))' results.pso_rate results.iterations results.runtime_seconds results.pso_power_W], 'PSO_MATLAB_30次结果.csv');
fprintf('ANALYTIC_REFERENCE=%.10f BEST_GAP=%.10g\n',ref,ref-max(results.pso_rate));
