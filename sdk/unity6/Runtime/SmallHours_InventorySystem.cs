// Small Hours Universal Game Asset SDK v2.2.0 (MIT) — https://small-hours-assets.vercel.app/
using System;
using System.Collections.Generic;
using System.IO;
using UnityEngine;
using UnityEngine.Events;

namespace SmallHours.StarterKit
{
    /// <summary>
    /// Scene-independent inventory rules exposed as a component for Inspector events.
    /// Each stack owns a copy of its definition. Saves include the quantities and equipment
    /// flags, so no ScriptableObject instance IDs need to survive a player restart.
    /// </summary>
    public sealed class SmallHours_InventorySystem : MonoBehaviour
    {
        /// <summary>None denotes consumables and ordinary loot. One item per other slot may be equipped.</summary>
        public enum Slot { None, Helm, Weapon, Shield, Armor, Ring, Boots }

        /// <summary>Serialized stat block. Use lowercase IDs matching the icon catalog.</summary>
        [Serializable]
        public sealed class Item
        {
            public string id;
            public Slot slot;
            public int hp, mp, xp, attack, guard, magic;
        }

        /// <summary>One mutable stack. Equipped items still belong to inventory.</summary>
        [Serializable]
        private sealed class Stack
        {
            public Item item;
            public int count;
            public bool equipped;
        }

        /// <summary>Versioned data-transfer object. JsonUtility requires a wrapper around lists.</summary>
        [Serializable]
        private sealed class SaveData
        {
            public int schema = 1, hp = 62, mp = 48, xp, gold;
            public List<Stack> stacks = new List<Stack>();
        }

        /// <summary>Committed item ID and amount added.</summary>
        public UnityEvent<string, int> itemAdded = new UnityEvent<string, int>();
        /// <summary>Consumed ID after the vitals and stack changed.</summary>
        public UnityEvent<string> itemUsed = new UnityEvent<string>();
        /// <summary>Slot and new ID, with an empty ID on unequip.</summary>
        public UnityEvent<Slot, string> equipmentChanged = new UnityEvent<Slot, string>();
        /// <summary>New total after a successful transaction.</summary>
        public UnityEvent<int> goldChanged = new UnityEvent<int>();
        /// <summary>Refresh all views after a validated load without replaying purchase events.</summary>
        public UnityEvent restored = new UnityEvent();

        private SaveData data = new SaveData();
        public int Gold => data.gold;
        public int HP => data.hp;
        public int MP => data.mp;
        public int XP => data.xp;

        /// <summary>Validate both inspector definitions and deserialized records with the same rules.</summary>
        /// <param name="item">Candidate effect or gear.</param>
        /// <returns>True for named items with finite slot choices and nonnegative effects.</returns>
        private static bool Valid(Item item) =>
            item != null && !string.IsNullOrWhiteSpace(item.id) && Enum.IsDefined(typeof(Slot), item.slot)
            && item.hp >= 0 && item.mp >= 0 && item.xp >= 0 && item.attack >= 0 && item.guard >= 0 && item.magic >= 0
            && (item.slot == Slot.None || (item.hp == 0 && item.mp == 0 && item.xp == 0));

        /// <summary>Look up the owned quantity including equipment.</summary>
        /// <param name="id">Logical, case-sensitive stack key.</param>
        /// <returns>Zero if no record exists.</returns>
        public int Count(string id) => data.stacks.Find(s => s.item.id == id)?.count ?? 0;

        /// <summary>Merge only matching definitions. Copy the first definition to prevent external mutations.</summary>
        /// <param name="item">Item definition containing the stable ID.</param>
        /// <param name="amount">Positive number of items to grant.</param>
        /// <returns>False on invalid data, conflicting effects or overflow.</returns>
        public bool Add(Item item, int amount = 1)
        {
            if (!Valid(item) || amount < 1) return false;
            Stack stack = data.stacks.Find(s => s.item.id == item.id);
            if (stack == null)
            {
                stack = new Stack { item = JsonUtility.FromJson<Item>(JsonUtility.ToJson(item)) };
                data.stacks.Add(stack);
            }
            else if (stack.count > int.MaxValue - amount || JsonUtility.ToJson(stack.item) != JsonUtility.ToJson(item))
                return false;
            stack.count += amount;
            itemAdded.Invoke(item.id, amount);
            return true;
        }

        /// <summary>Apply a potion or training reward. A capped character keeps the unused item.</summary>
        /// <param name="id">Consumable stack key.</param>
        /// <returns>True when one unit was consumed.</returns>
        public bool Use(string id)
        {
            var stack = data.stacks.Find(s => s.item.id == id);
            if (stack == null || stack.count < 1 || stack.item.slot != Slot.None) return false;
            // Clamp before addition so a very large XP grant cannot wrap below zero.
            int hp = Math.Min(100 - HP, stack.item.hp);
            int mp = Math.Min(80 - MP, stack.item.mp);
            int xp = Math.Min(int.MaxValue - XP, stack.item.xp);
            if (hp == 0 && mp == 0 && xp == 0) return false;
            data.hp += hp;
            data.mp += mp;
            data.xp += xp;
            stack.count--;
            itemUsed.Invoke(id);
            return true;
        }

        /// <summary>Swap the occupant without duplicating or removing the previous item.</summary>
        /// <param name="id">Owned gear ID.</param>
        /// <returns>True if the slot now contains this gear.</returns>
        public bool Equip(string id)
        {
            var stack = data.stacks.Find(s => s.item.id == id);
            if (stack == null || stack.count < 1 || stack.item.slot == Slot.None) return false;
            Slot slot = stack.item.slot;
            foreach (var other in data.stacks)
                if (other.item.slot == slot) other.equipped = other == stack;
            equipmentChanged.Invoke(slot, id);
            return true;
        }

        /// <summary>Clear an occupied equipment slot.</summary>
        /// <param name="slot">An equipment slot other than None.</param>
        /// <returns>False for empty slots.</returns>
        public bool Unequip(Slot slot)
        {
            var stack = data.stacks.Find(s => s.equipped && s.item.slot == slot);
            if (stack == null) return false;
            stack.equipped = false;
            equipmentChanged.Invoke(slot, "");
            return true;
        }

        /// <summary>Aggregate all equipped gear using wider accumulators than the serialized stats.</summary>
        /// <returns>Attack, guard and magic in that order.</returns>
        public (long attack, long guard, long magic) Stats()
        {
            long attack = 0, guard = 0, magic = 0;
            foreach (var stack in data.stacks)
            {
                if (!stack.equipped) continue;
                attack += stack.item.attack;
                guard += stack.item.guard;
                magic += stack.item.magic;
            }
            return (attack, guard, magic);
        }

        /// <summary>Perform a signed purchase or reward with balance checks.</summary>
        /// <param name="delta">Negative for spending, positive for earning.</param>
        /// <returns>False if the request would overdraw or overflow.</returns>
        public bool ChangeGold(int delta)
        {
            if (delta < -Gold || delta > int.MaxValue - Gold) return false;
            data.gold += delta;
            goldChanged.Invoke(Gold);
            return true;
        }

        /// <summary>Write a sibling file first. Propagate IO failures to the game's save UI.</summary>
        /// <param name="path">Writable path, usually inside Application.persistentDataPath.</param>
        public void Save(string path)
        {
            string temp = path + ".tmp";
            File.WriteAllText(temp, JsonUtility.ToJson(data));
            if (File.Exists(path)) File.Replace(temp, path, null);
            else File.Move(temp, path);
        }

        /// <summary>Read a snapshot, validate ownership and swap once. File system failures propagate.</summary>
        /// <param name="path">Existing JSON save created by Save.</param>
        /// <returns>False for missing files, invalid JSON, unsupported schema or duplicate slot occupants.</returns>
        public bool Load(string path)
        {
            if (!File.Exists(path)) return false;
            SaveData next;
            try { next = JsonUtility.FromJson<SaveData>(File.ReadAllText(path)); }
            catch (ArgumentException) { return false; }
            if (next == null || next.schema != 1 || next.stacks == null || next.gold < 0 ||
                next.hp < 0 || next.hp > 100 || next.mp < 0 || next.mp > 80 || next.xp < 0) return false;
            var ids = new HashSet<string>();
            var occupied = new HashSet<Slot>();
            foreach (var stack in next.stacks)
            {
                if (stack == null || !Valid(stack.item) || stack.count < 0 || !ids.Add(stack.item.id)) return false;
                if (stack.equipped && (stack.count == 0 || stack.item.slot == Slot.None ||
                    !occupied.Add(stack.item.slot))) return false;
            }
            data = next;
            restored.Invoke();
            return true;
        }
    }
}
