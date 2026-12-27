using System.Collections.Generic;
using UnityEngine;

namespace SmallHours.StarterKit
{
    /// <summary>
    /// Reusable runtime clip/trigger switcher shared across Small Hours 3D Heroes,
    /// Monsters, Bosses, and Interactive Dungeon Traps in Unity 6 URP.
    /// </summary>
    [DisallowMultipleComponent]
    public class SmallHours_AnimStageController : MonoBehaviour
    {
        [SerializeField] private Animator targetAnimator;
        [SerializeField] private List<string> stateNames = new List<string>();

        private int _currentIndex;

        private void Awake()
        {
            if (targetAnimator == null)
            {
                targetAnimator = GetComponentInChildren<Animator>();
            }
        }

        public void PlayStateByIndex(int index)
        {
            if (targetAnimator == null || index < 0 || index >= stateNames.Count)
            {
                return;
            }
            _currentIndex = index;
            targetAnimator.CrossFadeInFixedTime(stateNames[index], 0.12f);
        }

        public void NextState()
        {
            if (stateNames.Count == 0) return;
            PlayStateByIndex((_currentIndex + 1) % stateNames.Count);
        }

        public void TriggerParameter(string triggerName)
        {
            if (targetAnimator != null && !string.IsNullOrEmpty(triggerName))
            {
                targetAnimator.SetTrigger(triggerName);
            }
        }
    }
}
