// Runs the diagram animations while they're in view and pauses them when they're off screen
if ("IntersectionObserver" in window && !matchMedia("(prefers-reduced-motion: reduce)").matches) {
  const watcher = new IntersectionObserver(entries => entries.forEach(entry => {
    const item = entry.target.classList;
    if (entry.intersectionRatio >= 0.5) item.add("playing");
    item.toggle("offscreen", !entry.isIntersecting);
  }), { threshold: [0, 0.5] });
  document.querySelectorAll("[data-play]").forEach(item => watcher.observe(item));
}
