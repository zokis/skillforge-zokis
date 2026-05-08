# p5.js Implementation Requirements

## 1. Seeded Randomness (Mandatory)
For reproducibility, every work must use seeded randomness. Same seed = same output.

```javascript
let seed = 12345; 
randomSeed(seed);
noiseSeed(seed);
```

## 2. Parameter Structure
Organize adjustments into a `params` object. Sliders should control qualities, not just values.

```javascript
let params = {
  seed: 12345,
  scale: 0.07,
  probability: 0.3,
  proportions: 1.618
};
```

## 3. UI and Template
- **Artifact:** One HTML file with inline p5.js and CSS.
- **Layout:** Sidebar (Left/Right) for controls, Canvas for art.
- **Brand:** Use clean typography (Poppins/Lora) and light, sophisticated UI colors.
- **Controls:** Include Previous/Next/Random seed buttons and the ability to download as PNG.

## 4. Craftsmanship Checklist
- **Balance:** Complexity without visual noise.
- **Harmony:** Thoughtful palettes, not random values.
- **Composition:** Visual hierarchy and flow.
- **Performance:** Optimized for real-time if animated.
