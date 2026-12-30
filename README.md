# TASCAM US-122MKII on Windows 11

How a TASCAM US-122MKII was set up on Windows 11 so Ableton Live and everything
else on the PC (browser included) can play through it at the same time.
Worked out on 2026-12-23.

**Result:** TASCAM's own ASIO driver can be shared. Live uses it over ASIO at
48000 Hz while Windows plays through the same interface. FlexASIO and ASIO4ALL
weren't needed.

## Tested with

| Item | Version |
|---|---|
| Windows | 11 Pro, build 26200 |
| TASCAM driver | 2.5.4.0 (2014) |
| Ableton Live | 12 Lite (12.4.16) |

## Settings

**Windows** (Settings → System → Sound)

- Output device: `Speakers (TASCAM US-122 MKII)`
- Format: 24-bit, 48000 Hz

**Ableton Live** (Options → Settings → Audio)

| Setting | Before | After |
|---|---|---|
| Driver Type | MME/DirectX | ASIO |
| Audio Device | TASCAM in, Realtek out | US-122 MKII / US-144 MKII |
| In/Out Sample Rate | 44100 | 48000 |
| Buffer Size | 8192 in, 4096 out | 128 samples |
| Overall Latency | 279 ms | 25 ms |

Windows and Live are both kept at 48000 Hz. Other combinations weren't tested.

## Volume

- The Windows volume only changes Windows sound (browser, games and so on). It
  was at 44% (-12.4 dB) here, so quiet browser sound was easy to miss next to
  Live.
- Live's level is set by its own Main fader.
- The headphone level on the interface changes both.

## If something doesn't play

- **Browser silent just after changing Live's driver or sample rate:** reload
  the tab. The first Windows stream opened after a change failed with
  `0x88890004` (`AUDCLNT_E_DEVICE_INVALIDATED`). Later ones were fine.
- **Browser silent all the time:** check its output in Settings → System →
  Sound → Volume mixer. It may be going to a different device.
- **Every app silent, videos stuck at 0:00, music players won't start:** the
  TASCAM's Windows output has jammed. See below.
- **Crackling:** try a buffer of 256 samples, from Hardware Setup in Live's
  audio settings.

## When the Windows output jams

Seen once, on 2026-12-30. Windows showed the TASCAM as working and unmuted, but
nothing played through it. YouTube sat at 0:00 and a local music player wouldn't
start. The Realtek output was fine.

To check for it, run `scripts\beep-test.ps1`. A jammed output reports `STALLED`
and `played 0.00 s of 9 s`.

**Fix:** unplug the TASCAM's own USB cable, wait 5 seconds, plug it back in and
reload the browser tab. Then check Live is still at 48000 Hz.

These didn't clear it:

- Setting Live back to 48000 Hz
- Turning off Live's audio engine

The cause isn't confirmed. There are two suspects:

- The TASCAM connected while the laptop was in standby with its lid closed.
- Live opened at 44100 Hz while Windows was at 48000 Hz. Live had gone back to
  44100 Hz after updating from 12.4.16 to 12.4.17, so check the sample rate
  after an update.

## Scripts

Neither script changes any settings.

| Script | What it does |
|---|---|
| `scripts/audio-status.ps1` | Lists each active output with its volume and mute state, and the apps using it |
| `scripts/beep-test.ps1` | Plays about 9 seconds of beeps through the default Windows output, in shared mode |

```powershell
powershell -ExecutionPolicy Bypass -File scripts\audio-status.ps1
powershell -ExecutionPolicy Bypass -File scripts\beep-test.ps1
```

To check that sharing works, leave Live open on the ASIO driver, put headphones
on at a low level and run the beep test. **Trust your ears, not the output.**
`OK` only means Windows accepted the sound, not that it reached the headphones.

No TASCAM files are included here. The driver is on
[TASCAM's download page](https://tascam.jp/int/product/us-122mkii/download).
