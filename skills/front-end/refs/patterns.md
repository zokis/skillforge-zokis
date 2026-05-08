# Technical Patterns & Refinement

## Typography Pairs
| Display (Bold/Unique) | Body (Refined/Readable) |
| :--- | :--- |
| Fraunces | Source Serif |
| Uncut Sans | Newsreader |
| Space Mono | DM Sans |
| Bebas Neue | Lora |

## Visual Textures
### Noise Overlay
```css
.noise::before {
  content: "";
  position: absolute;
  inset: 0;
  opacity: 0.05;
  pointer-events: none;
  background-image: url("data:image/png;base64,..."); /* base64 noise */
}
```

### Mesh Gradient
```css
.mesh {
  background-color: #ff6b35;
  background-image: 
    radial-gradient(at 40% 20%, #f7c948 0px, transparent 50%),
    radial-gradient(at 80% 0%, #ff6b35 0px, transparent 50%),
    radial-gradient(at 0% 50%, #d64933 0px, transparent 50%);
}
```

## Spatial Surprises
- **Offset Headers:** Don't center or align left. Use `margin-left: 20%` or `translate`.
- **Layer Overlap:** Use negative margins or `z-index` to let elements collide intentionally.
- **Diagonal Flow:** Use `skew` or `clip-path` to break the horizontal boredom.

## Movement
- **Staggered Entry:** Use `animation-delay` on child elements.
- **Transformative Hovers:** Go beyond color changes. Use `scale`, `rotate`, or `clip-path` transitions.
