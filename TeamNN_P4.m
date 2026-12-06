% Team NN | ECE 231 Problem 4 | Cable output by two methods
% Replace NN in the filename and header with the assigned team number.

%% Setup
teamNo = [];  % Fill in the assigned integer and look up f0, A, and tau.
% Convert the team table's time constant from milliseconds to seconds.
fs = 100000;  % Samples per second.
t = 0:1/fs:1-1/fs;
tTwoSeconds = 0:1/fs:2-1/fs;
K = 75;

%% Cable output
% TODO: Compute yA from the cable-output Fourier coefficients.
% TODO: Convolve the two-second heartbeat with the sampled impulse response
% and keep the last second as yB.

%% Figure and measurements
% TODO: Plot the ideal heartbeat, yA, and yB over two periods.
% TODO: Report the maximum difference between yA and yB as a percentage of A.

% Add this script's local functions below.
