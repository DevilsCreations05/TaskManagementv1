function displayInPopup(message) {
    const popup = document.createElement('div');
    popup.style.position = 'fixed';
    popup.style.top = '50%';
    popup.style.left = '50%';
    popup.style.transform = 'translate(-50%, -50%)';
    popup.style.backgroundColor = 'white';
    popup.style.border = '1px solid red';
    popup.style.padding = '20px';
    popup.style.boxShadow = '0 0 10px rgba(0, 0, 0, 0.1)';
    popup.style.zIndex = 1000;

    popup.innerHTML = `
        <h3>Error</h3>
        <p>${message}</p>
        <button onclick="closePopup()">Close</button>
    `;

    document.body.appendChild(popup);
}

function closePopup() {
    const popup = document.querySelector('div');
    if (popup) {
        popup.remove();
    }
}
