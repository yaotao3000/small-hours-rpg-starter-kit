// Small Hours Universal Game Asset SDK v2.3.0 (MIT) — https://small-hours-assets.vercel.app/
using System.IO;
using UnityEngine;
using UnityEngine.UI;

namespace SmallHours.StarterKit
{
    /// <summary>
    /// Attach to a GameObject in a uGUI scene. Assign generated catalog, theme bindings,
    /// an optional stage and two optional clips. Wire buttons to the public methods.
    /// The example owns its save slot and grants starter gear only on a fresh character.
    /// </summary>
    [RequireComponent(typeof(SmallHours_InventorySystem))]
    public sealed class SmallHours_QuickstartExample : MonoBehaviour
    {
        public SmallHours_ThemeApplier skin;
        public SmallHours_IconCatalog icons;
        public SmallHours_AnimStageController stage;
        public SmallHours_AudioDirector audioDirector;
        public AudioClip roomMusic, drinkSound;
        public Image potion;
        public Text status;
        private SmallHours_InventorySystem bag;
        private string SavePath => Path.Combine(Application.persistentDataPath, "small-hours-example.json");

        /// <summary>Restore or seed the player after all components have received Awake.</summary>
        private void Start()
        {
            bag = GetComponent<SmallHours_InventorySystem>();
            bag.itemUsed.AddListener(OnUse);
            bag.restored.AddListener(Refresh);
            if (!bag.Load(SavePath))
            {
                bag.Add(new SmallHours_InventorySystem.Item { id = "hp_vial", hp = 30 }, 3);
                bag.Add(new SmallHours_InventorySystem.Item {
                    id = "sword", attack = 12, slot = SmallHours_InventorySystem.Slot.Weapon
                });
                bag.Equip("sword");
                bag.ChangeGold(128);
            }
            if (skin) skin.ApplyTheme(skin.initialTheme);
            if (potion && icons) potion.sprite = icons.GetIcon("hp_vial");
            if (stage) stage.PlaySemantic("idle");
            if (audioDirector) audioDirector.CrossfadeTo(roomMusic);
            Refresh();
        }

        /// <summary>Show the committed model values, including any restored weapon bonus.</summary>
        private void Refresh()
        {
            if (status) status.text = $"HP {bag.HP}/100   Potions {bag.Count("hp_vial")}   ATK {bag.Stats().attack}   Gold {bag.Gold}";
        }

        /// <summary>Play the effect only after a successful consumption.</summary>
        /// <param name="id">The consumed item from the inventory event.</param>
        private void OnUse(string id)
        {
            if (id == "hp_vial" && audioDirector) audioDirector.PlaySfx(drinkSound);
            Refresh();
        }

        /// <summary>Connect to a Drink button. A full character keeps the potion.</summary>
        public void Drink() => bag.Use("hp_vial");

        /// <summary>Connect to a training button on a rig with an attack alias.</summary>
        public void Attack() { if (stage) stage.PlaySemantic("attack"); }

        /// <summary>Persist the current bag. Reload the scene to verify restoration.</summary>
        public void SaveGame() => bag.Save(SavePath);

        /// <summary>Remove runtime subscriptions when the example is destroyed.</summary>
        private void OnDestroy()
        {
            if (!bag) return;
            bag.itemUsed.RemoveListener(OnUse);
            bag.restored.RemoveListener(Refresh);
        }
    }
}
