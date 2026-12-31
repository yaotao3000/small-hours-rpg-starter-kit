using UnityEngine;
using UnityEngine.UIElements;

namespace SmallHours.Parchment
{
    [RequireComponent(typeof(UIDocument))]
    public sealed class Parchment : MonoBehaviour
    {
        readonly string[] lines = {
            "The lanterns are lit! Shall we take the long way home?",
            "Follow the gold lights past the tea shop.",
            "One last stop for warm chestnuts?"
        };
        Label speech, prompt;
        int page;

        void Start()
        {
            var root = GetComponent<UIDocument>().rootVisualElement;
            speech = root.Q<Label>("speech");
            prompt = root.Q<Label>("prompt");
            ShowPage();
        }

        void Update()
        {
            if (!View.Click && !View.Press("space")) return;
            page = (page+1)%lines.Length;
            ShowPage();
        }

        void ShowPage()
        {
            speech.text = lines[page];
            prompt.text = $"{page+1:00} / {lines.Length:00}      Click to continue  >";
        }
    }
}
