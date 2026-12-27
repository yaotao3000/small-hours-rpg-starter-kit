# 05 · Adaptive music and SFX

## The audio contract

The free distribution contains no music or sound effects. For a two-cue test, assign two licensed tracks from [Cozy Fantasy & RPG Game Music Vol. 1](https://yaotao3000.itch.io/cozy-fantasy-rpg-music-vol-1) or your own library.

The directors accept imported streams or clips and ignore a null request. This lets the same gameplay event work during silent prototyping and after a sound designer assigns assets. Keep the director alive across scene changes if you want a transition to survive loading.

```text
        exploration cue                       encounter cue
               |                                     |
          deck A * cos(a)                      deck B * sin(a)
               +-----------------+-------------------+
                                 v
                            Music bus -----+
     pickups -> voice 0                    |
       steps -> voice 1  ---> SFX bus -----+--> Master --> output
      combat -> voice N                    |
                                dialogue --+
```

Use streaming compression for long tracks where appropriate and a short, low-latency format for frequently triggered attacks. Audition the first playback on a target device. A stalled decode can defeat the value of a preallocated voice pool.

## Equal power, step by step

For elapsed seconds e and a positive duration d, set t = clamp(e / d, 0, 1). Let a = πt / 2. Multiply the outgoing signal by cos(a) and the incoming one by sin(a). The sum of squared gains is one, keeping expected power roughly stable for uncorrelated, similarly loud tracks.

| Elapsed in a 1.2 s fade | t | Outgoing linear | Incoming linear | Sum of squares |
| ---: | ---: | ---: | ---: | ---: |
| 0.0 s | 0 | 1.0000 | 0.0000 | 1 |
| 0.3 s | 0.25 | 0.9239 | 0.3827 | 1 |
| 0.6 s | 0.5 | 0.7071 | 0.7071 | 1 |
| 0.9 s | 0.75 | 0.3827 | 0.9239 | 1 |
| 1.2 s | 1 | 0.0000 | 1.0000 | 1 |

At midpoint each deck is approximately −3.01 dB. Identical, phase-aligned signals can sum to about +3 dB. Opposite waveforms can cancel. Leave headroom and test correlated stems by ear and meter. A silent outgoing deck makes the first request a fade-in. Pass zero seconds to start immediately.

### Transition policy

```text
silent -- request A --> fading in --> A active
A active -- request B --> A to B -- end --> B active
                         |                  |
                         +-- C then D ------+--> B to D
```

Both decks are occupied during a fade. The director stores only the newest pending request. This trades up to one fade of response time for continuity. The outgoing deck stops before the next transition starts. Re-requesting the current playing clip in the steady state leaves its playhead intact. Null never clears the queue. A nonpositive duration cuts immediately when the request reaches the front. Neither engine implementation quantizes changes to musical bars.

## Godot integration

Create Music and SFX buses in the Audio panel. The director falls back to Master for missing buses. Set export properties before adding the node. Select loop behavior in the stream’s import settings. Connect encounter, victory and pickup signals to game commands like these.

```gdscript
extends Node
@export var village: AudioStream
@export var battle: AudioStream
@export var pickup: AudioStream
var director := SmallHoursAudioDirector.new()

func _ready() -> void:
    director.pool_size = 12
    add_child(director)
    director.crossfade_to(village, 0.0)

func set_combat(active: bool) -> void:
    director.crossfade_to(battle if active else village, 1.2)

func collect_item() -> void:
    director.play_sfx(pickup, 0.035)
```

If your cue data uses filenames, scan once and map each stem. Avoid inferring encounter semantics from alphabetical order. Ensure IDs are unique across sound packs or prefix them by pack ID.

```gdscript
func audio_paths() -> Dictionary:
    var result := {}
    for pack in SmallHoursPackRegistry.get_packs_by_kind("audio_pack"):
        for path in SmallHoursPackRegistry.files_under(pack.audio_dir, ["ogg", "wav", "mp3"]):
            var key := path.get_file().get_basename()
            result[pack.id + "/" + key] = path
    return result
```

Call `load(path) as AudioStream` for a chosen cue before the fight. Godot processing follows the node’s process mode. To continue through a paused scene set `director.process_mode = Node.PROCESS_MODE_ALWAYS` and test whether that matches the rest of your pause behavior.

## Unity integration

Attach SmallHours_AudioDirector once to a persistent object. Assign Music and Effects AudioMixerGroups and a pool size. The two decks loop. The component advances with unscaledDeltaTime so a pause using timeScale alone still permits a fade. The clips must already be available when requested.

```csharp
using UnityEngine;
using SmallHours.StarterKit;

public sealed class ArenaAudio : MonoBehaviour
{
    public SmallHours_AudioDirector director;
    public AudioClip combat, peaceful, impact;
    public void Enter() => director.CrossfadeTo(combat, 0.8f);
    public void Leave() => director.CrossfadeTo(peaceful, 1.6f);
    public void Hit() => director.PlaySfx(impact, 0.04f);
}
```

## Set a voice budget and mix

An eight-voice pool plays eight independent tails. A ninth simultaneous hit steals a voice in round-robin order if none are idle. A 200 ms sample triggered 20 times per second averages four active voices. Allow headroom for bursts and measure maximum concurrent voices. Keep critical narration on its own source so combat cannot steal a sentence. The default jitter varies playback speed from 0.94 to 1.06. Use zero on speech, tuned sounds or synchronized actions.

Treat **−14 LUFS integrated** as an optional reference for a captured demo, not a universal game delivery requirement. A bus fader in dB cannot set LUFS directly. Capture a representative minute including quiet movement, combat, a transition and simultaneous impacts. Measure the final stereo print using an integrated loudness meter and a true-peak meter. If the print measures −17 LUFS, a starting correction is +3 dB only if peak headroom permits it. Remeasure after limiting. For a web preview, start with a ceiling around −1 dBTP and check the encoded file. Preserve player sliders and comfortable dialogue intelligibility.

Check silence, null clips, repeated cues, a mid-fade reversal and a burst above pool capacity. The [live test](../verification/run_sdk_tests.gd) uses silent PCM to verify transitions and bounded allocation. It cannot judge mix quality or audible loop seams. Listen with the actual game assets before release.

[Contents](00-HANDBOOK-INDEX.md) · [Next chapter](06-API-REFERENCE.md)
