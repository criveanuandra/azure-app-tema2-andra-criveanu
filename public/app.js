async function loadItems() {
  const res = await fetch("/items");
  const items = await res.json();

  const list = document.getElementById("list");
  list.innerHTML = "";

  items.forEach(i => {
    const li = document.createElement("li");
    li.innerText = i.value;
    list.appendChild(li);
  });
}

async function addItem() {
  const input = document.getElementById("input");
  const value = input.value.trim();
  if (!value) return;

  await fetch("/items", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ value })
  });

  input.value = "";
  loadItems();
}

document.addEventListener("DOMContentLoaded", () => {
  document.getElementById("btn").addEventListener("click", addItem);
  loadItems();
});
