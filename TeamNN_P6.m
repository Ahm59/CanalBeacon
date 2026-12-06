% Team NN | ECE 231 Problem 6 | Removal of the 50 Hz hum
% Replace NN in the filename and header with the assigned team number.

%% Setup
teamNo = [];  % Fill in the assigned integer and look up f0, A, tau, and B.
% Convert the team table's time constant from milliseconds to seconds.
fs = 100000;  % Samples per second.
t = 0:1/fs:1-1/fs;
K = 75;
fHum = 50;  % Hz.
noiseStd = 0.05;  % V.

%% Hum removal
% TODO: Rebuild the same yA and seeded received signal used in Problem 5.
% TODO: Zero the +50 Hz and -50 Hz bins in the full FFT and invert it.

%% Figures and measurements
% TODO: Plot two periods of r, the cleaned signal, and yA.
% TODO: Plot the cleaned spectrum and compare the heartbeat peaks before and after.
% TODO: Report the RMS difference between the cleaned signal and yA in volts.

% Add this script's local functions below.
