function animateMessages() {
  const messageElements = document.querySelectorAll('[data-streaming]');
  messageElements.forEach(el => {
    if (el.dataset.animated) return;
    el.dataset.animated = 'true';

    const text = el.textContent;
    const words = text.split(' ');
    el.textContent = '';

    let index = 0;
    const interval = setInterval(() => {
      if (index < words.length) {
        el.textContent += (index === 0 ? '' : ' ') + words[index];
        index++;
      } else {
        clearInterval(interval);
      }
    }, 40);
  });
}

const observer = new MutationObserver(() => {
  animateMessages();
});

observer.observe(document.body, {
  childList: true,
  subtree: true,
});

animateMessages();
