% Team 01 | Phase 1, Problem 2 | Rebuilding the Heartbeat
clear; clc; close all;

% Team 01 sends a 20 Hz square wave with levels +2 V and -2 V.
A = 2;
f0 = 20;
fs = 100e3;
t = 0:1/fs:1-1/fs;

% Build one ideal period, then repeat it for one second.
halfPeriod = fs/(2*f0);                 % 2500 samples in half a period
onePeriod = [A*ones(1,halfPeriod), -A*ones(1,halfPeriod)];
onePeriod([1, halfPeriod+1]) = 0;       % Midpoint at the two switching instants
x = repmat(onePeriod,1,f0);

% Plot only the first two periods (100 ms). Measure peaks on the full second.
show = t < 2/f0;
ms = 1000*t(show);
figure('Color','w');
axes('Color','w','XColor','k','YColor','k');
stairs(ms,x(show),'k-','LineWidth',1.3,'DisplayName','Ideal square wave');
hold on;

limits = [5 25 75];                     % Highest harmonic in each reconstruction
styles = {':','--','-'};                % Make the curves distinguishable in print
colors = [0.4 0.4 0.4; 0.1 0.1 0.1; 0 0.2 0.63];
fprintf(' K     Peak (V)     Overshoot (%% of A)\n');

for j = 1:length(limits)
    K = limits(j);
    wave = zeros(size(t));              % Start a new sum for this K
    for k = 1:2:K                       % Only odd harmonics appear: 1, 3, 5, ...
        wave = wave + 4*A/(pi*k) * sin(2*pi*k*f0*t);
    end

    peak = max(wave);
    overshoot = 100*(peak-A)/A;         % Height above the +2 V plateau
    fprintf('%2d     %.6f     %.4f\n',K,peak,overshoot);
    plot(ms,wave(show),styles{j},'Color',colors(j,:),'LineWidth',1.1, ...
        'DisplayName',sprintf('K = %d',K));
end

% More harmonics narrow the ringing near each edge. The overshoot persists.
xlim([0 2*1000/f0]); grid on;
xlabel('Time (ms)','Color','k'); ylabel('Voltage (V)','Color','k');
title('Rebuilding the 20 Hz heartbeat','Color','k');
legend('Location','southoutside','Orientation','horizontal','Color','w','TextColor','k');
