const copies = [
    { copy_id: 1, book_id: 1, title: "Книга №1", author: "Булгаков М.А.", status: "available" },
    { copy_id: 2, book_id: 2, title: "Книга №2", author: "Оруэлл Дж.", status: "available" },
    { copy_id: 3, book_id: 3, title: "Книга №3", author: "Роулинг Дж.", status: "available" },
    { copy_id: 4, book_id: 4, title: "Книга №4", author: "Стругацкий А.", status: "available" },
    { copy_id: 5, book_id: 5, title: "Книга №5", author: "Стругацкий Б.", status: "issued" },
    { copy_id: 6, book_id: 6, title: "Книга №6", author: "Толстой Л.Н.", status: "available" }
];

const clients = [
    { client_id: 1, full_name: "Клиент №1" },
    { client_id: 2, full_name: "Клиент №2" },
    { client_id: 3, full_name: "Клиент №3" },
    { client_id: 4, full_name: "Клиент №4" },
    { client_id: 5, full_name: "Клиент №5" }
];

const bookings = [];
const bookingItems = [];
let nextBookingId = 101;
let nextItemId = 1;

const catalogList = document.getElementById("catalogList");
const emptySearch = document.getElementById("emptySearch");
const searchInput = document.getElementById("searchInput");
const searchBtn = document.getElementById("searchBtn");
const resetSearch = document.getElementById("resetSearch");
const clientSelect = document.getElementById("client");
const selectedInfo = document.getElementById("selectedInfo");
const bookingForm = document.getElementById("bookingForm");
const messageEl = document.getElementById("message");
const bookingResult = document.getElementById("bookingResult");

let query = "";

function statusLabel(status) {
    if (status === "available") return "Свободен";
    if (status === "issued") return "На руках";
    if (status === "booked") return "В брони";
    return status;
}

function renderClients() {
    clients.forEach(c => {
        const opt = document.createElement("option");
        opt.value = c.client_id;
        opt.textContent = c.full_name;
        clientSelect.appendChild(opt);
    });
}

function getSelectedCopyIds() {
    const checked = catalogList.querySelectorAll("input[type='checkbox']:checked");
    return Array.from(checked).map(cb => Number(cb.value));
}

function updateSelectedInfo() {
    const ids = getSelectedCopyIds();
    if (ids.length === 0) {
        selectedInfo.textContent = "ничего не выбрано";
    } else {
        selectedInfo.textContent = ids.map(id => "№ " + id).join(", ");
    }
}

function renderCatalog() {
    catalogList.innerHTML = "";
    const q = query.trim().toLowerCase();
    const filtered = copies.filter(c =>
        c.title.toLowerCase().includes(q) ||
        c.author.toLowerCase().includes(q) ||
        String(c.copy_id).includes(q)
    );

    resetSearch.style.display = q ? "inline" : "none";
    emptySearch.style.display = filtered.length === 0 ? "block" : "none";

    filtered.forEach(c => {
        const li = document.createElement("li");
        li.className = "item";
        const disabled = c.status !== "available" ? "disabled" : "";
        const checked = c.status === "available" && c.copy_id <= 2 ? "checked" : "";

        li.innerHTML = `
            <input type="checkbox" value="${c.copy_id}" ${checked} ${disabled}>
            <span class="code">№ ${c.copy_id}</span>
            <span class="title">${c.title} (${c.author})</span>
            <span class="status ${c.status}">${statusLabel(c.status)}</span>
        `;
        catalogList.appendChild(li);
    });

    catalogList.querySelectorAll("input[type='checkbox']").forEach(cb => {
        cb.addEventListener("change", updateSelectedInfo);
    });
    updateSelectedInfo();
}

function showMessage(text, type) {
    messageEl.textContent = text;
    messageEl.className = "message " + type;
    messageEl.style.display = "block";
}

function hideMessage() {
    messageEl.style.display = "none";
}

function handleSubmit(e) {
    e.preventDefault();
    hideMessage();
    bookingResult.style.display = "none";

    const clientId = Number(clientSelect.value);
    const selectedIds = getSelectedCopyIds();

    if (!clientId) {
        showMessage("Выберите клиента.", "error");
        return;
    }
    if (selectedIds.length === 0) {
        showMessage("Выберите хотя бы один экземпляр.", "error");
        return;
    }

    const busy = selectedIds.filter(id => {
        const c = copies.find(x => x.copy_id === id);
        return !c || c.status !== "available";
    });
    if (busy.length > 0) {
        showMessage(
            `Экземпляр № ${busy[0]} уже забронирован или выдан. Уберите его из списка или выберите другой.`,
            "error"
        );
        return;
    }

    const bookingId = nextBookingId++;
    bookings.push({ booking_id: bookingId, client_id: clientId, created_at: "2024-12-10", due_date: "2024-12-25" });

    selectedIds.forEach(copyId => {
        bookingItems.push({ item_id: nextItemId++, booking_id: bookingId, copy_id: copyId, returned_at: null });
        const copy = copies.find(c => c.copy_id === copyId);
        copy.status = "booked";
    });

    const client = clients.find(c => c.client_id === clientId);
    const itemsHtml = selectedIds.map(id => {
        const c = copies.find(x => x.copy_id === id);
        return `<div style="margin-top:8px;"><strong>№ ${id}</strong> — ${c.title} <span class="status booked">В брони</span></div>`;
    }).join("");

    bookingResult.innerHTML = `
        <div><strong>Бронь № ${bookingId} оформлена</strong> — ${client.full_name}</div>
        ${itemsHtml}
    `;
    bookingResult.style.display = "block";

    renderCatalog();
    clientSelect.value = "";
}

searchInput.addEventListener("input", () => {
    query = searchInput.value;
    renderCatalog();
});

searchBtn.addEventListener("click", () => {
    query = searchInput.value;
    renderCatalog();
});

resetSearch.addEventListener("click", () => {
    query = "";
    searchInput.value = "";
    renderCatalog();
});

bookingForm.addEventListener("submit", handleSubmit);

renderClients();
renderCatalog();
