// Loader Quotes
const loaderQuotes = [
  "Loading... If this takes too long, blame the internet gremlins!",
  "Reticulating splines... whatever that means.",
  "Did you try turning it off and on again?",
  "Loading... Please wait. Or don't. I'm just a loader, not a cop.",
  "Almost there! (But not really, I just like saying that.)",
  "If you stare at this loader long enough, you'll see a dolphin. Maybe.",
  "Loading... because instant gratification is overrated.",
  "Fun fact: 99% of loading is just me thinking about pizza.",
  "This loader is powered by coffee and bad puns.",
  "Loading... Your patience is being tested. Please stand by.",
  "Why did the loader cross the road? To get to the other side of your data!",
  "Loading... Please enjoy this brief existential crisis.",
  "If loading was an Olympic sport, I'd win gold in procrastination.",
  "Loading... Don't worry, I'm almost done. (I say that a lot.)",
  "This loader is 100% gluten free.",
  "Loading... If you can read this, you're too close.",
  "Loading... Please wait while I calculate the meaning of life.",
  "Loading... If you're bored, try blinking rapidly.",
  "Loading... The suspense is killing me too!",
  "Loading... I hope you brought snacks."
];
// Loader Animations (multiple types)
const loaderAnimations = [
  {
    type: 'css',
    className: 'loader-cube',
    markup: `<div class='loader-cube'>
      <div class='front'></div><div class='back'></div>
      <div class='right'></div><div class='left'></div>
      <div class='top'></div><div class='bottom'></div>
    </div>`
  },
  {
    type: 'css',
    className: 'loader-halloween',
    markup: `<div class='loader-halloween'>
      <div class='pumpkin'>
        <div class='eye left'></div>
        <div class='eye right'></div>
        <div class='mouth'></div>
      </div>
    </div>`
  },
  {
    type: 'css',
    className: 'loader-progressbar',
    markup: `<div class='loader-progressbar'><div class='bar'></div></div>`
  },
  {
    type: 'css',
    className: 'loader-balloons',
    markup: `<div class='loader-balloons'>
      <div class='balloon balloon1'></div>
      <div class='balloon balloon2'></div>
      <div class='balloon balloon3'></div>
    </div>`
  },
  {
    type: 'css',
    className: 'loader-boxes',
    markup: `<div class='loader-boxes'>
      <div class='box box1'></div>
      <div class='box box2'></div>
      <div class='box box3'></div>
    </div>`
  },
  // Black & White Rotating Dots
  {
    type: 'css',
    className: 'loader-bw-dots',
    markup: `<div class='loader-bw-dots'>
      <div class='dot dot1'></div>
      <div class='dot dot2'></div>
      <div class='dot dot3'></div>
      <div class='dot dot4'></div>
      <div class='dot dot5'></div>
      <div class='dot dot6'></div>
      <div class='dot dot7'></div>
      <div class='dot dot8'></div>
    </div>`
  },
  // Black & White Pulsing Bars
  {
    type: 'css',
    className: 'loader-bw-bars',
    markup: `<div class='loader-bw-bars'>
      <div class='bar bar1'></div>
      <div class='bar bar2'></div>
      <div class='bar bar3'></div>
      <div class='bar bar4'></div>
      <div class='bar bar5'></div>
    </div>`
  }
];

function createLoaderHTML() {
  if (document.getElementById('commonLoader')) return; // Prevent duplicates
  const loader = document.createElement('div');
  loader.id = 'commonLoader';
  loader.className = 'loader-overlay';
  loader.style.display = 'none';
  loader.innerHTML = `
    <div class="loader-content">
      <div id="loaderAnimation"></div>
      <div id="loaderMessage" class="loader-message"></div>
    </div>
  `;
  document.body.appendChild(loader);
}

function showLoader({ message = '', gifPath = '' } = {}) {
  createLoaderHTML();
  const loader = document.getElementById('commonLoader');
  const anim = document.getElementById('loaderAnimation');
  const msg = document.getElementById('loaderMessage');
  // Pick random animation if no gifPath
  if (gifPath) {
    anim.innerHTML = `<img src="${gifPath}" alt="Loading..." style="width:64px;height:64px;">`;
  } else {
    // Pick random CSS animation
    const animObj = loaderAnimations[Math.floor(Math.random() * loaderAnimations.length)];
    anim.innerHTML = animObj.markup;
  }
  // Set message or random quote
  msg.textContent = message || loaderQuotes[Math.floor(Math.random() * loaderQuotes.length)];
  loader.style.display = 'flex';
}
function hideLoader() {
  const loader = document.getElementById('commonLoader');
  if (loader) loader.style.display = 'none';
}
// Expose globally
window.showLoader = showLoader;
window.hideLoader = hideLoader; 