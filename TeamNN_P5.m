% Team NN | ECE 231 Problem 5 | Spectrum of the received signal
% Replace NN in the filename and header with the assigned team number.

%% Setup
teamNo = [];  % Fill in the assigned integer and look up f0, A, tau, and B.
% Convert the team table's time constant from milliseconds to seconds.
fs = 100000;  % Samples per second.
t = 0:1/fs:1-1/fs;
K = 75;
fHum = 50;  % Hz.
noiseStd = 0.05;  % V.

%% Received signal and spectrum
% TODO: Rebuild yA locally using Problem 4's Fourier series method.
% TODO: Add the hum and noise generated with rng(teamNo), then take the FFT.

%% Figures and measurements
% TODO: Plot two periods of r and the single-sided spectrum up to 20*f0 Hz.
% TODO: Compare amplitudes at f0, 3*f0, 5*f0, and 50 Hz with the predictions.
% TODO: Compare the measured and predicted cable gain at the three harmonics.

% Add this script's local functions below.
