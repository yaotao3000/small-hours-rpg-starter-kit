// Small Hours Universal Game Asset SDK v2.2.0 (MIT) — https://small-hours-assets.vercel.app/
using UnityEngine;
using UnityEngine.Audio;

namespace SmallHours.StarterKit
{
    /// <summary>
    /// Two looping music decks and a bounded bank of effect voices. Components are
    /// created once. Playback uses unscaled seconds so menus can fade while time is paused.
    /// </summary>
    [DisallowMultipleComponent]
    public sealed class SmallHours_AudioDirector : MonoBehaviour
    {
        [SerializeField, Range(1, 64)] private int poolSize = 8;
        [SerializeField] private AudioMixerGroup musicBus, effectsBus;
        private readonly AudioSource[] decks = new AudioSource[2];
        private AudioSource[] effects;
        private AudioClip queued;
        private int active, next;
        private float elapsed, duration, queuedSeconds;

        /// <summary>Create independent sources for overlapping effects and music tails.</summary>
        private void Awake()
        {
            for (int i = 0; i < decks.Length; i++) decks[i] = Voice(musicBus, true);
            effects = new AudioSource[Mathf.Clamp(poolSize, 1, 64)];
            for (int i = 0; i < effects.Length; i++) effects[i] = Voice(effectsBus, false);
        }

        /// <summary>Build a nonspatial source with an optional mixer route.</summary>
        /// <param name="group">Mixer destination, or null to use the default output.</param>
        /// <param name="loop">True for music decks.</param>
        /// <returns>A stopped AudioSource owned by this GameObject.</returns>
        private AudioSource Voice(AudioMixerGroup group, bool loop)
        {
            var source = gameObject.AddComponent<AudioSource>();
            source.playOnAwake = false;
            source.spatialBlend = 0;
            source.outputAudioMixerGroup = group;
            source.loop = loop;
            return source;
        }

        /// <summary>Fade to a clip. During an active transition the newest request supersedes the queue.</summary>
        /// <param name="clip">Imported music, or null when the pack is optional.</param>
        /// <param name="seconds">Transition duration. Nonpositive values perform an immediate cut.</param>
        public void CrossfadeTo(AudioClip clip, float seconds = 1.2f)
        {
            if (!clip || !decks[0] || !isActiveAndEnabled) return;
            if (duration > 0) { queued = clip; queuedSeconds = seconds; return; }
            if (decks[active].clip == clip && decks[active].isPlaying) return;
            var incoming = decks[1 - active];
            incoming.clip = clip;
            incoming.volume = 0;
            incoming.Play();
            elapsed = 0;
            duration = Mathf.Max(seconds, 0f);
            if (duration == 0) Finish();
        }

        /// <summary>Cosine and sine on a quarter-circle keep squared gains summing to one.</summary>
        private void Update()
        {
            if (duration <= 0) return;
            elapsed += Time.unscaledDeltaTime;
            float angle = Mathf.Clamp01(elapsed / duration) * Mathf.PI * 0.5f;
            decks[active].volume = Mathf.Max(0f, Mathf.Cos(angle));
            decks[1 - active].volume = Mathf.Sin(angle);
            if (elapsed >= duration) Finish();
        }

        /// <summary>Retire the silent deck before consuming any pending request.</summary>
        private void Finish()
        {
            decks[active].Stop();
            active = 1 - active;
            decks[active].volume = 1;
            duration = 0;
            var pending = queued;
            queued = null;
            if (pending) CrossfadeTo(pending, queuedSeconds);
        }

        /// <summary>Prefer a free voice. When saturated, steal in round-robin order.</summary>
        /// <param name="clip">A short effect, or null to skip.</param>
        /// <param name="pitchJitter">Fractional random offset, clamped to half speed either way.</param>
        public void PlaySfx(AudioClip clip, float pitchJitter = 0.06f)
        {
            if (!clip || effects == null || !isActiveAndEnabled) return;
            for (int i = 0; i < effects.Length && effects[next].isPlaying; i++)
                next = (next + 1) % effects.Length;
            var source = effects[next];
            next = (next + 1) % effects.Length;
            source.Stop();
            source.clip = clip;
            float jitter = Mathf.Clamp(pitchJitter, 0, 0.5f);
            source.pitch = 1f + Random.Range(-jitter, jitter);
            source.Play();
        }
    }
}
