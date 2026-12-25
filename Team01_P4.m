% Team 01 | ECE 231 Problem 4 | Cable output by two methods
% team 1 numbers
A = 2;
f0 = 20;
fs = 100e3;
w_0 = 2*pi*f0;
T = 1/f0;
tau = 2e-3;
t = 0:1/fs:1-1/fs;
% Defining input signal
signal_x = A * (mod(t, T) < T/2) - A * (mod(t, T) >= T/2);

t_x = 0:1/fs:2-1/fs;
signal_x_2s = A * (mod(t_x, T) < T/2) - A * (mod(t_x, T) >= T/2);

syms  t_sym
% getting output signal from cable effect using CTFS method 1 (A)
kVals = [-75: -1, 1:75];
a_0 = 0
b_0 = 0;   % k = 0 term
%defining ak only when k is odd
a_k = (4./(1j*kVals*pi)) .* mod(kVals, 2);
%frequency response
H_jkw = 1./(1 + 1j*kVals*w_0*tau);
%Defining FS coefficient of output signal
b_k = a_k .* H_jkw;
signal_Ya = sum(b_k.' .* exp(1j * kVals.' * w_0 * t), 1);
%getting the real part of the signal
signal_Ya = real(signal_Ya);

%getting the output signal method 2 (B)
t_h = 0:1/fs:10*tau;
h = (1/tau) * exp(-t_h/tau) .* (t_h >= 0);

dt = 1/fs;
%Using convolution
y_full = conv(signal_x_2s, h) * dt;

signal_Yb = y_full(fs+1:2*fs);   % keep only the last second
t_Yb = 1:dt:2-dt;

%(C) plotting x(t), yA(t), yB(t)
t2 = 0:1/fs:(2*T - 1/fs);

x2 = signal_x(1: length(t2));

ya2 = signal_Ya(1:length(t2));

yb2 = signal_Yb(1:length(t2));

figure
plot(t2, x2, 'k', t2, ya2, 'b--', t2, yb2, 'r-.')
grid on
xlabel('Time (s)')
ylabel('Amplitude')
legend('x(t)', 'yA(t)', 'yB(t)')

%(D) largest difference between yA(t) and yB(t)
difference = abs(signal_Ya - signal_Yb);
MAX_differnce = (max(difference)* 100)/A;
disp("Largest difference between yA(t) and yB(t) = " + MAX_differnce + " %");
