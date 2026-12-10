const steps = [...document.querySelectorAll(".steps details")];
const image = document.querySelector("#demo-image");
const caption = document.querySelector("#demo-caption");

for (const step of steps) {
  step.addEventListener("toggle", () => {
    if (!step.open) return;
    for (const other of steps) {
      if (other !== step) other.open = false;
    }
    image.alt = step.dataset.alt;
    image.src = step.dataset.image;
    caption.textContent = step.dataset.caption;
  });
}
