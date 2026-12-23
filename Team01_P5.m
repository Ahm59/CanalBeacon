% Team 01 | ECE 231 Problem 5 | Spectrum of the received signal
% Builds r = cable output + hum + noise, plots it and its spectrum, and
% compares measured amplitudes and cable gain with Problem 3.

%% Setup
clear; close all; clc;  % remove old variables, close figures, clear the Command Window
teamNo = 1;  % our team number
p = teamParameters(teamNo);  % get our f0, A, tau and B
fs = 100000;  % sampling rate: 100000 samples per second
t = 0:1/fs:1-1/fs;  % time of each sample over 1 s (in seconds)
K = 75;  % use harmonics k = -75 to 75
fHum = 50;  % hum frequency in Hz
noiseStd = 0.05;  % noise standard deviation in volts

%% Received signal and spectrum
% Rebuild yA with Problem 4's Fourier series, then add hum and seeded noise.
[yA, bk] = cableSeries(t, p.f0, p.A, p.tau, K);  % cable output yA and its coefficients bk
r = receivedSignal(t, yA, p.B, fHum, noiseStd, teamNo);  % received signal = yA + hum + noise

% Take the FFT
[freqHz, amplitudeV] = singleSidedSpectrum(r, fs);  % frequency axis and amplitude of each frequency

%% Figures and measurements
% Figure 1: r(t) over two periods
figure;  % open a new figure window
plot(t*1000, r);  % plot r against time in ms
xlim([0, 2000/p.f0]);  % show two periods (in ms)
grid on;  % show grid lines
xlabel('Time (ms)');  % label the horizontal axis
ylabel('Voltage (V)');  % label the vertical axis
title(sprintf('Team %d: received signal r(t), two periods', teamNo));  % title with the team number

% Figure 2: single-sided amplitude spectrum, 0 to 20*f0
show = freqHz <= 20*p.f0;  % select frequencies from 0 to 20*f0
figure;  % open a new figure window
stem(freqHz(show), amplitudeV(show), 'Marker', 'none');  % draw each frequency as a vertical line
hold on;  % keep the lines while adding markers
% mark the four peaks used in the table (bins are 1 Hz apart, so index = f + 1)
hFreq = [1 3 5]*p.f0;  % the frequencies f0, 3f0 and 5f0
plot(hFreq, amplitudeV(hFreq+1), 'ko');  % black circles on the three heartbeat peaks
plot(fHum, amplitudeV(fHum+1), 'rs');  % red square on the hum peak
hold off;  % finished adding to this figure
xlim([0, 20*p.f0]);  % frequency axis from 0 to 20*f0
grid on;  % show grid lines
xlabel('Frequency (Hz)');  % label the horizontal axis
ylabel('Amplitude (V)');  % label the vertical axis
title(sprintf('Team %d: single-sided amplitude spectrum of r(t)', teamNo));  % title with the team number
legend('Spectrum', 'f_0, 3f_0, 5f_0', '50 Hz hum');  % explain the lines and markers

% Table: measured against predicted amplitude
k = [1 3 5];  % harmonic numbers used in the tables
measured = amplitudeV(k*p.f0 + 1);  % read the FFT amplitudes (index = frequency + 1)
% bk is stored for k = -K:K, so harmonic k sits at index K+1+k
predicted = 2*abs(bk(K+1+k));  % predicted amplitudes 2|bk|
errPct = 100*(measured - predicted)./predicted;  % percentage error of each harmonic

humMeasured = amplitudeV(fHum + 1);  % FFT amplitude at 50 Hz
humErrPct   = 100*(humMeasured - p.B)/p.B;  % percentage error of the hum against B

fprintf('\nTeam %d: f0 = %g Hz, A = %g V, tau = %g ms, B = %g V\n', ...  print the team parameters
        teamNo, p.f0, p.A, p.tau*1000, p.B);  % values to print
fprintf('\nAmplitudes\n');  % print the first table's heading
fprintf('%-10s %9s %14s %15s %10s\n', 'Component', 'f (Hz)', 'Measured (V)', 'Predicted (V)', 'Error (%)');  % print the column names
names = {'f0', '3f0', '5f0'};  % row labels
for i = 1:3  % one row for each of the three harmonics
    fprintf('%-10s %9g %14.5f %15.5f %10.3f\n', names{i}, k(i)*p.f0, measured(i), predicted(i), errPct(i));  % print one harmonic's row
end
fprintf('%-10s %9g %14.5f %15.5f %10.3f\n', 'Hum', fHum, humMeasured, p.B, humErrPct);  % print the hum row

% Measured |H| = measured amplitude / input amplitude 2|ak|
ak = heartbeatCoefficients(k, p.A);  % input coefficients ak at k = 1, 3, 5
Hmeasured = measured ./ (2*abs(ak));  % measured gain = output amplitude / input amplitude
Htheory   = abs(cableResponse(k*p.f0, p.tau));  % gain predicted by Problem 3
HerrPct   = 100*(Hmeasured - Htheory)./Htheory;  % percentage error of the gain

fprintf('\nCable gain |H|\n');  % print the second table's heading
fprintf('%-10s %9s %14s %15s %10s\n', 'Component', 'f (Hz)', 'Measured', 'Problem 3', 'Error (%)');  % print the column names
for i = 1:3  % one row for each of the three harmonics
    fprintf('%-10s %9g %14.5f %15.5f %10.3f\n', names{i}, k(i)*p.f0, Hmeasured(i), Htheory(i), HerrPct(i));  % print one harmonic's row
end

%% ---------------- Local functions ----------------

% Team row from page 3 of the brief
function p = teamParameters(teamNo)  % returns the parameters of one team
    %      f0  A  tau(ms)  B
    T = [  20  2  2.0  1.0;   8  1  6.6  0.5;  34  4  0.9  2.0  % one row per team: f0, A, tau (ms), B
           14  3  1.9  1.5;  28  5  1.4  2.5;  42  2  1.3  1.0
           12  1  2.7  0.5;  38  4  0.7  2.0;  22  3  1.8  1.5
           30  5  1.8  2.5;  19  2  1.7  1.0;  44  1  0.6  0.5
           24  4  1.7  2.0;  36  3  1.5  1.5;  26  5  1.2  2.5
           40  2  0.7  1.0;  23  1  1.7  0.5;  32  4  1.7  2.0];
    p.f0  = T(teamNo,1);  % fundamental frequency (Hz)
    p.A   = T(teamNo,2);  % square-wave amplitude (V)
    p.tau = T(teamNo,3)/1000;  % time constant, converted from ms to s
    p.B   = T(teamNo,4);  % hum amplitude (V)
end

% Fourier coefficients of the square wave (Problem 1):
% ak = 2A/(j*pi*k) for odd k, and 0 for k = 0 or even k
function ak = heartbeatCoefficients(k, A)  % square-wave Fourier coefficients
    ak = zeros(size(k));  % start with all zeros (DC and even k stay zero)
    odd = mod(k, 2) ~= 0;  % true where k is odd
    ak(odd) = 2*A ./ (1j*pi*k(odd));  % formula 2A/(j*pi*k) for odd k
end

% Cable frequency response H = 1/(1 + j*w*tau)
function H = cableResponse(freqHz, tau)  % cable gain at the given frequencies
    H = 1 ./ (1 + 1j*2*pi*freqHz*tau);  % H = 1/(1 + j*2*pi*f*tau)
end

% Add up the Fourier series: sum of ck * exp(j*2*pi*k*f0*t)
function s = synthesizeSeries(t, f0, k, ck)  % builds a signal from its Fourier coefficients
    s = zeros(size(t));  % start with a zero signal
    for i = 1:numel(k)  % go through every harmonic
        s = s + ck(i)*exp(1j*2*pi*k(i)*f0*t);  % add this harmonic's complex exponential
    end
    s = real(s);  % keep the real part
end

% Cable output by Fourier series: bk = ak * H(k*w0)
function [yA, bk] = cableSeries(t, f0, A, tau, K)  % Method A: cable output by Fourier series
    k  = -K:K;  % negative and positive harmonic numbers
    bk = heartbeatCoefficients(k, A) .* cableResponse(k*f0, tau);  % output coefficients: bk = ak times H
    yA = synthesizeSeries(t, f0, k, bk);  % add up the series to get yA
end

% Recording = cable output + hum + repeatable noise
function r = receivedSignal(t, yA, B, fHum, noiseStd, teamNo)  % makes the recorded signal
    rng(teamNo);  % fix the random seed so the noise repeats
    n = noiseStd*randn(size(t));  % random noise with 0.05 V standard deviation
    r = yA + B*cos(2*pi*fHum*t) + n;  % add cable output, hum and noise
end

% FFT -> single-sided amplitude in volts (signal length must be even)
function [freqHz, amplitudeV, X] = singleSidedSpectrum(signal, fs)  % FFT to single-sided amplitude
    N = numel(signal);  % number of samples
    X = fft(signal);  % Fourier transform of the signal
    amplitudeV = abs(X(1:N/2+1))/N;  % keep 0 to fs/2 and divide by N
    % double the positive frequencies to include the negative half
    % (DC and Nyquist appear only once, so they are not doubled)
    amplitudeV(2:end-1) = 2*amplitudeV(2:end-1);  % double all except DC and Nyquist
    freqHz = (0:N/2)*fs/N;  % frequency of each bin in Hz
end
