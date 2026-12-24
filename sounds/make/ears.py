"""Numbers for sounds nobody here can hear: length, loudness, when the loudest moment is, and how the tones are spread.
ears.py <beginning of a name> ..."""
import glob
import sys

import numpy as np

import dsp

for n in sys.argv[1:]:
    for f in sorted(glob.glob(f"out/takes/{n}*.npy")):
        x = np.load(f).astype(float)
        e = np.sqrt(np.convolve(x**2, np.ones(441) / 441, "same"))
        sp, fr = np.abs(np.fft.rfft(x)) ** 2, np.fft.rfftfreq(len(x), 1 / dsp.SR)
        parts = [10 * np.log10(sp[(fr >= a) & (fr < z)].sum() / sp.sum() + 1e-9) for a, z in ((0, 80), (80, 250), (250, 1000), (1000, 4000), (4000, 22050))]
        print(f"{f.split('/')[-1][:-4]:22s} {len(x) / dsp.SR:5.2f} s {dsp.loudness(x):6.1f} dB, phone {dsp.loudness(dsp.phone(x)):6.1f}, peak {abs(x).max():.2f}, loudest at {np.argmax(e) / dsp.SR:.2f} s, tones {' '.join(f'{v:6.1f}' for v in parts)}")
