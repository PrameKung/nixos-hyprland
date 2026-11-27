# AI prompt template for a Quickshell interaction demo

Replace the bracketed fields and give this prompt to a coding assistant.

## Prompt

Create a single, self-contained HTML demo for the Quickshell **[feature]**. Save it as **[output path]**. The demo should help me understand **[interaction or animation]** by letting me try it and follow the code as it runs.

### References

- Read **[QML source paths]** and inspect related geometry, styles, assets, and state handlers.
- Use `demos/highlight-demo.html` as the reference for page structure and the **Play code** experience.
- Use `demos/notification-demo.html` as the reference for the fixed isometric camera, exploded layers, and live geometry readouts.
- Reuse the real component’s labels, dimensions, colors, and icons where applicable. Use **[presentation style]** and **[states to reproduce]**. State any approximations.

### Page and interaction

1. Put a title and one short explanation above a single demo panel. Inside the panel, place the controls, interactive preview, live values, code trace, and current-step explanation in that order. Put usage instructions below the panel.
2. Include **Play code**, **Reset preview**, and **Exploded 3D**. Direct interaction should run at the reference speed where known. **Play code** should pause on each step and slow down the movement enough to inspect it. Keep reset and repeat interactions predictable.
3. Show compact pseudocode using the source component’s concepts. Highlight the active line as it executes. Display the actual values that explain the change, such as **[state, selected index, target size, visible size, or progress]**. Distinguish a value that updates immediately from one that changes during animation.
4. In **Exploded 3D**, use a fixed isometric view and separate the real visual layers along the depth axis. Label them in front-to-back order. Use **[layers, e.g. actions, icon and text, shell surface]** and update the legend as layers appear or disappear. Keep the preview interactive in both views and measure geometry before projection.
5. Keep the HTML portable. Inline CSS, JavaScript, and required assets. Support keyboard controls and reduced motion. Simulate any desktop or system action inside the preview.

Verify the direct interaction, stepped playback, reset, 3D toggle, and readout updates. Report which checks ran and whether the result was visually inspected in a browser. Deliver the HTML file and a short description of how to use it.
