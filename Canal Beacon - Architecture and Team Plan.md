# The Canal Beacon

ECE 231 · Fall 2026 · MATLAB architecture and five-person work plan

This is a working plan for the team. The assignment sets the problem statements, team parameters, submission rules, and dates. The file layout, local function names, and member assignments below are proposed. Use your assigned team number for every numerical result. The team writes its own report and recommendation under the course’s AI rule.

## 1. Architecture

Use four standalone MATLAB scripts, one each for Problems 2, 4, 5, and 6. Each script sets `teamNo` at the top, loads its own parameters, establishes the one-second time grid, and defines the functions it calls at the end of the same `.m` file. Each script can then run in a fresh MATLAB session with only that file available. The optional Problem 8 uses the same pattern.

```text
Assigned team parameters + one-second sample grid
  |--> P2: square wave + Fourier reconstructions --> overshoot measurements
  |
  |--> P4: RC cable response from Fourier series (yA)
  |        RC cable response from convolution (yB) --> method comparison
  |
  `--> P5 / P6: rebuild P4's yA + 50 Hz hum + seeded noise --> r
           |--> P5: FFT --> measured and predicted amplitudes, measured gain
           `--> P6: FFT --> zero +/-50 Hz bins --> inverse FFT --> cleaned signal
                       `--> P8, optional: inverse RC response --> two reconstructions
```

Problem 1 supplies the input Fourier coefficients. Problem 3 supplies the RC response and cable-output coefficients. Agree on those formulas and function signatures before merging the scripts. Member 1 owns `teamParameters` and the heartbeat helpers, Member 2 owns the cable helpers, and Member 3 owns the recording and FFT helpers. The other script owners copy the approved local functions they need. Phase 2 scripts independently reproduce the same Method A `yA` and recording `r`, so the spectrum and cleaning results describe the same data.

## 2. Planned file tree

```text
Project/
├── Canal Beacon - Architecture and Team Plan.md
├── TeamNN_Progress.md      # Checkpoint draft, any file format is accepted
├── TeamNN_P2.m             # Fourier reconstruction and overshoot
├── TeamNN_P4.m             # Cable output by Fourier series and convolution
├── TeamNN_P5.m             # Received signal, spectrum, and amplitude table
├── TeamNN_P6.m             # Hum removal, cleaned spectrum, and residual RMS
├── TeamNN_P8.m             # Optional bonus, if attempted
├── TeamNN_Report.pdf       # Part 1 (P1–P4) and Part 2 (P5–P7)
└── TeamNN_Slides.pdf       # Presentation slides
```

Replace `NN` with your two-digit team number in filenames. For example, team 7 uses `Team07_P2.m`, while the value passed to `teamParameters` and `rng` is `7`. The assignment specifies the MATLAB naming pattern. The other filenames above are suggestions.

## 3. Parameters and data conventions

Look up the assigned row on page 3 of the brief. Use the same values in both phases.

| Parameter | Value to pass | Where it is used |
| --- | --- | --- |
| `teamNo` | Assigned integer from 1 to 18 | Team row lookup, file headers, and `rng(teamNo)` |
| `f0` | Team fundamental frequency in Hz | Square wave, harmonic frequencies, and plot range |
| `A` | Team square-wave amplitude in V | Square wave, Fourier coefficients, and percentage metrics |
| `tauMs` → `tau` | Team time constant in ms, converted with `tau = tauMs/1000` | RC response and impulse response, which take seconds |
| `B` | Team hum amplitude in V | Recording and predicted 50 Hz amplitude |
| `fs` | `100000` Hz | All scripts, FFT axes and bins, convolution scaling |
| `t` | `0:1/fs:1-1/fs` in seconds | One-second analysis grid of `N = 100000` samples |
| `fHum`, `noiseStd` | `50` Hz and `0.05` V | Hum waveform, noise generation, and notch frequency |
| `K` | `5`, `25`, `75` for P2 and `75` for Method A | Highest harmonic index in `k = -K:K`, including both signs |

Use row vectors for time series, harmonics, coefficients, and spectra. For time plots, display two periods with `xlim([0, 2/f0])`. Compute measurements on the full one-second record. The proposed square-wave convention is `+A` in the first open half-period, `-A` in the second, and zero at exact transitions, where the brief leaves the sample value open. Use integer sample indices to identify transitions reliably.

## 4. Local functions

The signatures are in MATLAB notation. Keep figure generation and the problem-specific measurements in each script body. Put a header comment at the top with the team number, problem number, and purpose, and comment the main steps.

| Signature | Parameters and result | Files |
| --- | --- | --- |
| `p = teamParameters(teamNo)` | Takes the assigned team number. Returns a struct with `f0`, `A`, `tau`, `B`, `fs`, `fHum`, and `noiseStd` using the units above. | All |
| `x = idealHeartbeat(t, f0, A, fs)` | Takes grid samples `t` in seconds, `f0` in Hz, `A` in V, and `fs` in Hz. Returns the square wave in V. Also accepts the two-second grid for P4. | P2, P4, P8 |
| `ak = heartbeatCoefficients(k, A)` | Takes integer harmonic indices and `A` in V. Returns the corresponding P1 coefficients in V, with DC and even indices set to zero. | All |
| `s = synthesizeSeries(t, f0, k, ck)` | Takes a time grid, the fundamental in Hz, and equal-length vectors of indices and complex coefficients. Sums `ck` times `exp(1j*2*pi*k*f0*t)` for each harmonic and returns the real signal in V. P2 passes `ak` and Method A passes `bk`. | All |
| `H = cableResponse(freqHz, tau)` | Takes signed frequencies in Hz and the time constant in seconds. Returns the complex gain `1./(1 + 1j*2*pi*freqHz*tau)` at those frequencies. | P4, P5, P6, P8 |
| `[yA, bk] = cableSeries(t, f0, A, tau, K)` | Builds `k = -K:K`, sets `bk = ak .* cableResponse(k*f0, tau)`, and synthesizes `yA`. Returns `bk` in the same order as `k` for P5 predictions. | P4, P5, P6, P8 |
| `yB = cableConvolution(x2, fs, tau, N)` | Takes `2*N` input samples, the sample rate, the time constant in seconds, and the one-second sample count. Samples `h(t)` from `0` through `10*tau` on the sample grid, computes `conv(x2,h)/fs`, and returns samples `N+1:2*N` in V. | P4 |
| `r = receivedSignal(t, yA, B, fHum, noiseStd, teamNo)` | Takes the time grid, Method A output, hum amplitude and frequency, noise standard deviation, and team number. Calls `rng(teamNo)` immediately before drawing noise with `noiseStd*randn(size(t))`. Returns `yA + B*cos(2*pi*fHum*t) + noise` in V. | P5, P6, P8 |
| `[freqHz, amplitudeV, X] = singleSidedSpectrum(signal, fs)` | Takes a real row signal and sample rate. Returns the nonnegative frequency axis, the single-sided amplitude in V, and the full unscaled complex FFT `X`. Divide by `N` and double the interior positive-frequency amplitudes. For this even-length record, keep DC and Nyquist at their original scale after dividing by `N`. | P5, P6 |
| `Xclean = removeHumBins(X, fs, fHum)` | Takes the full unshifted FFT and zeros its conjugate pair at `+fHum` and `-fHum`. Returns the edited complex FFT. P6 and P8 recover the cleaned signal with `real(ifft(Xclean))` when needed. | P6, P8 |
| `xRecovered = undoCable(Xclean, fs, tau, limitHz)` | Takes the cleaned full FFT, sample rate, time constant in seconds, and cutoff in Hz. Multiplies retained bins by `1 + 1j*2*pi*fSigned*tau`, where `fSigned` is the signed FFT frequency in Hz, keeps `abs(fSigned) <= limitHz`, and returns `real(ifft(...))` in V. Call with `75*f0` and `fs/2`. | P8 only |

**FFT bin convention.** The one-second record gives `df = fs/N = 1` Hz. For a requested positive frequency `f` on the grid, `q = round(f/df)` is its zero-based bin number. MATLAB indices are `q+1` for `+f` and `N-q+1` for `-f`. The 50 Hz notch therefore edits indices `51` and `99951` of the full FFT. Use the positive index to read P5’s single-sided amplitudes. In P8, use signed frequencies in unshifted FFT order and include the unpaired Nyquist bin in the full-band run. The real inverse takes the real contribution of that bin.

## 5. Task list

| ID | Task and checkable output | Needs |
| --- | --- | --- |
| T01 | Confirm the assigned team row and lock units, naming, sample grid, and helper signatures. Check all four row values against page 3 and verify `N = 100000`. | Assigned team number |
| T02 | **P1.** Derive `ak` by hand, check DC and even terms vanish and odd terms are purely imaginary, and calculate the team’s `abs(a1)` and `abs(a3)`. Hand the formula to the MATLAB owners. | T01 |
| T03 | **P2.** Rebuild and plot all three `K` cases with the ideal square over two periods. Record each peak and `100*(max(xK)-A)/A`. Explain how the edge oscillations change with `K` and whether adding harmonics removes the peak overshoot. | T02 |
| T04 | **P3.** Derive `H(jω)` by hand and obtain `bk` using the LTI eigenfunction property. Calculate fundamental gain and phase in degrees, `2*abs(a1)`, `2*abs(b1)`, and `fc = 1/(2*pi*tau)`. Compare `fc` with `f0`. | T01, T02 |
| T05 | **P4.** Implement both methods, generate the two-period overlay of `x`, `yA`, and `yB`, and report `100*max(abs(yA-yB))/A`. Check for the expected few-percent difference and account for finite harmonic count, sampled convolution, and impulse-response truncation. Link amplitude, rounding, and lag to the P3 numbers in three or four sentences. | T04 |
| T06 | Build the Phase 2 recording and FFT helpers. Check `yA` matches P4, repeated calls with the team seed reproduce the same `r`, and a synthetic `B*cos(2*pi*50*t)` gives a peak of `B` V at 50 Hz. Hand the helpers and checks to the P6 owner. | T01, T05 |
| T07 | **P5.** Plot `r` over two periods and its single-sided spectrum over `0` to `20*f0` Hz. For `f0`, `3*f0`, `5*f0`, and 50 Hz, tabulate measured amplitudes beside `2*abs(bk)` at `k = 1, 3, 5` and `B` at 50 Hz. For the three harmonics, divide measured amplitudes by their corresponding `2*abs(ak)` and compare with theoretical `abs(H)`. Explain the odd harmonics, shrinking peaks, and hum identification. | T04, T06 |
| T08 | **P6.** Zero the two hum bins and invert. Overlay `r`, the cleaned signal, and `yA` over two periods. Plot the cleaned spectrum. Verify the hum drops to numerical zero and the heartbeat peaks at `f0`, `3*f0`, and `5*f0` agree before and after within numerical precision. Record `sqrt(mean((cleaned-yA).^2))` in V, explain the residual, and address the `f0 = 10` Hz case, where 50 Hz is the fifth harmonic. | T06 |
| T09 | **P8, optional.** Compare both inverse RC reconstructions against the ideal square. Report both RMS errors in V and explain the effect of high-frequency noise amplification on the full-band reconstruction. | T08 |
| T10 | **P7.** Write one team-authored recommendation paragraph and summarize it on the slides. Use the team’s numbers to explain what the heartbeat contains, what the cable changes, where the hum is, how strong it is, and whether it can be safely removed. | T02–T05, T07, T08 |
| T11 | **Checkpoint.** Collect current evidence into one progress file and upload it to Canvas. Include each owner’s status and whatever results are available by the checkpoint. | T01 and then-current progress |
| T12 | **Report.** Assemble Part 1 and Part 2 in a single PDF. Include hand derivations, labeled figures with units, tables, and team-authored explanations. Discuss every figure in the text. End with who did what. | T02–T08, T10 and T09 if attempted |
| T13 | **Slides and rehearsal.** Export a PDF with the story, plots, and team numbers. Rehearse all five speaking segments and rotate Q&A so everyone can explain the analysis and any line of MATLAB code. | T07, T08, T10 |
| T14 | **Clean-session check.** Copy each `.m` file by itself to a test folder and run it in a fresh MATLAB session, for example with `run('TeamNN_P2.m')` after substituting the team number. Check that it runs without errors and produces the expected figures and values. Check the comments, compare `yA` across P4/P5/P6 and `r` across P5/P6, and open both PDFs to verify the figures and numbers against the scripts. | T03, T05, T07, T08, T12, T13 and T09 if attempted |
| T15 | **Final handoff.** Upload one team package to Canvas and verify the submission receipt before the deadline. Give the five-person presentation the next day. | T14 |

## 6. Work split for five people

Replace Member 1–5 with your names. Each problem owner gives the report lead their own derivations or explanation, final figures, and measured values.

| Member | Primary tasks | What to hand over | Presentation |
| --- | --- | --- | --- |
| **1 · Heartbeat and checkpoint** | T01, T02, T03, T11 | Team parameter row, P1 derivation and coefficient formula, P2 script and overshoot results, checkpoint file and receipt | Story, four questions, and P1/P2 · 1:25 |
| **2 · Cable analysis** | T04, T05 | P3 derivation and numerical predictions, P4 script and overlay, reviewed Method A helper for Members 3 and 4 | Cable theory and two methods · 1:25 |
| **3 · Received signal and spectrum** | T06, T07 | Reviewed recording/FFT functions, P5 script, amplitude and gain table, recording for cross-checking P6 | Spectrum and measured hum · 1:25 |
| **4 · Hum removal and MATLAB checks** | T08, T14 MATLAB checks, T09 if attempted | P6 script, before/after peak comparison, residual RMS, clean-session run results, optional P8 comparisons | FFT notch, residual, and 10 Hz case · 1:25 |
| **5 · Recommendation and final handoff** | T10, T12, T13, T14 PDF checks, T15 | Team-authored P7, assembled report and slide PDFs, rehearsal schedule, final Canvas receipt | Recommendation with team results · 1:20 |

## 7. Dates and final submission

| Date | What the team should have ready |
| --- | --- |
| **13 Dec 2026, 11:59 p.m. · Course checkpoint** | One progress file on Canvas. Any format is allowed. Missing the checkpoint costs 20% of the project grade. |
| **19 Dec · Suggested internal target** | P1–P4 results agreed and the Phase 2 recording and FFT helpers verified. |
| **23 Dec · Suggested internal target** | P5–P7 results and draft figures ready for the report and slides. |
| **27 Dec · Suggested internal target** | Clean-session runs complete, both PDFs checked, and full rehearsal done. |
| **28 Dec 2026, 11:59 p.m. · Final deadline** | One Canvas submission with the report PDF, four MATLAB scripts, and slides PDF. Include `TeamNN_P8.m` and the comparison results if attempting the bonus. Page 2 lists PDF or PPT for slides and page 6 specifies PDF, so use PDF. |
| **29 Dec 2026 · Presentation** | Ten minutes total. The speaking slots above add up to seven minutes, leaving about three minutes for Q&A. All five members speak. Q&A is graded individually. |

See *ECE231 Fall 2026 Project*, pp. 2–7, for the timeline, parameter table, problem statements, submission rules, and grading.
