% Team 01 | Phase 1, Problem 2 | Rebuilding the Heartbeat
clear; clc; close all;

% Set the signal values and make a one-second time grid.
A = 2;
f0 = 20;
fs = 100e3;
t = 0:1/fs:1-1/fs;

% Make one square-wave period and repeat it.
halfPeriod = fs/(2*f0);
onePeriod = [A*ones(1,halfPeriod), -A*ones(1,halfPeriod)];
onePeriod([1, halfPeriod+1]) = 0;       % Use 0 V where the signal switches.
x = repmat(onePeriod,1,f0);

% Plot the first two periods.
show = t < 2/f0;
ms = 1000*t(show);
figure('Color','w');
axes('Color','w','XColor','k','YColor','k');
stairs(ms,x(show),'k-','LineWidth',1.3,'DisplayName','Ideal square wave');
hold on;

limits = [5 25 75];
styles = {':','--','-'};
colors = [0.4 0.4 0.4; 0.1 0.1 0.1; 0 0.2 0.63];
fprintf(' K     Peak (V)     Overshoot (%% of A)\n');

for j = 1:length(limits)
    K = limits(j);
    % Add the odd sine waves up to K.
    wave = zeros(size(t));
    for k = 1:2:K
        wave = wave + 4*A/(pi*k) * sin(2*pi*k*f0*t);
    end

    % Find the peak over the full second and compare it with A.
    peak = max(wave);
    overshoot = 100*(peak-A)/A;
    fprintf('%2d     %.6f     %.4f\n',K,peak,overshoot);
    plot(ms,wave(show),styles{j},'Color',colors(j,:),'LineWidth',1.1, ...
        'DisplayName',sprintf('K = %d',K));
end

xlim([0 2*1000/f0]); grid on;
xlabel('Time (ms)','Color','k'); ylabel('Voltage (V)','Color','k');
title('Rebuilding the 20 Hz heartbeat','Color','k');
legend('Location','southoutside','Orientation','horizontal','Color','w','TextColor','k');
