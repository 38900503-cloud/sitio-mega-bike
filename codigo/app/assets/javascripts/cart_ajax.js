(function () {
  function updateBadge(count) {
    const link = document.querySelector(".mbk-cart-link");
    if (!link) return;

    let badge = link.querySelector(".mbk-cart-badge");
    if (count > 0) {
      if (!badge) {
        badge = document.createElement("span");
        badge.className = "mbk-cart-badge";
        link.appendChild(badge);
      }
      badge.textContent = count;
    } else if (badge) {
      badge.remove();
    }

    if (badge) {
      // Quitar y reponer la clase para poder repetir la animacion de "pop".
      badge.classList.remove("mbk-cart-badge");
      void badge.offsetWidth;
      badge.classList.add("mbk-cart-badge");
    }
  }

  function showFeedback(form, text, ok) {
    const box = form.parentElement && form.parentElement.querySelector(".mbk-add-to-cart-feedback");
    if (box) {
      box.textContent = text;
      box.classList.toggle("text-success", ok);
      box.classList.toggle("text-danger", !ok);
      box.hidden = false;
      clearTimeout(box._hideTimeout);
      box._hideTimeout = setTimeout(() => { box.hidden = true; }, 3000);
      return;
    }

    const button = form.querySelector('[type="submit"]');
    if (!button) return;
    const original = button.value || button.textContent;
    if (button.tagName === "INPUT") button.value = text;
    else button.textContent = text;
    setTimeout(() => {
      if (button.tagName === "INPUT") button.value = original;
      else button.textContent = original;
    }, ok ? 1200 : 2200);
  }

  function lockButtonAtMax(button) {
    if (!button) return;
    const text = "Ya agregaste todo el stock";
    if (button.tagName === "INPUT") button.value = text;
    else button.textContent = text;
    button.disabled = true;
  }

  document.addEventListener("submit", function (e) {
    const form = e.target;
    if (!form.classList || !form.classList.contains("mbk-add-to-cart-form")) return;
    if (form.dataset.bypassAjax === "1") return;

    e.preventDefault();

    const button = form.querySelector('[type="submit"]');
    if (button) button.disabled = true;
    let maxed = false;

    fetch(form.action, {
      method: "POST",
      body: new FormData(form),
      headers: { Accept: "application/json" },
      credentials: "same-origin",
    })
      .then((res) => {
        if (!res.ok) throw new Error("bad response");
        return res.json();
      })
      .then((data) => {
        updateBadge(data.cart_count);
        showFeedback(form, data.message || "Agregado al carrito!", data.ok !== false);
        maxed = !!data.maxed;
        if (maxed) lockButtonAtMax(button);
      })
      .catch(() => {
        // Si algo falla (red, etc.), hacemos un submit normal como respaldo.
        form.dataset.bypassAjax = "1";
        form.submit();
      })
      .finally(() => {
        if (button && !maxed) button.disabled = false;
      });
  });
})();
