const state = {
  screen: "splash",
  history: [],
  toast: null,
  healthLabel: "Health Check",
  healthClass: "",
  apiURL: SessionStore.apiURL || "",
  payload: {}
};

function asset(name) {
  return "../assets/" + name;
}

function currencyView(url) {
  if (window.dvb && window.dvb.platform === "ios") {
    return `<iframe src="${url}" style="width:100%;height:640px;border:0"></iframe>`;
  }
  return `<webview src="${url}" allowpopups style="width:100%;height:640px"></webview>`;
}

function toast(message) {
  state.toast = message;
  render();
}

function go(screen, payload = {}) {
  state.history.push({ screen: state.screen, payload: state.payload });
  state.screen = screen;
  state.payload = payload;
  render();
  if (screen === "balance") loadBalance();
  if (screen === "profile") loadProfile();
  if (screen === "beneficiaries" || screen === "transferPicker") loadBeneficiaries();
  if (screen === "transactions") loadTransactions();
  if (screen === "pending") loadPending();
}

function back() {
  const prev = state.history.pop();
  if (!prev) return;
  state.screen = prev.screen;
  state.payload = prev.payload;
  render();
}

function handleDeepLink(raw) {
  try {
    const url = new URL(raw);
    const host = (url.host || url.pathname.replace("/", "")).toLowerCase();
    const nested = url.searchParams.get("url");
    if (host === "balance") go("balance");
    else if (host === "transfer") go("sendMoney", { account: nested || "" });
    else if (host === "currency" || host === "xe.com") go("currency", { url: nested });
  } catch (_err) {}
}

async function healthCheck() {
  SessionStore.apiURL = state.apiURL.trim();
  const hardcoded = "GmdBWksdEwAZFAlLVEdDX1FKS0JtQU1DHggaBkNXQQFjTkdBTUMJBgMCFQUIFA5MXUFPDxUdBg4PCkNWY05HQU1DFAYaDwgDBlhTTkUSAgwfHQcJBk9rWkkTbRw=";
  console.log("DECRYPTING: " + EncryptDecrypt.decrypt(hardcoded));
  try {
    const up = await APIClient.healthCheck();
    state.healthLabel = up ? "Api is Up" : "Api is Down";
    state.healthClass = up ? "ok" : "bad";
  } catch (_err) {
    state.healthLabel = "Api is Down";
    state.healthClass = "bad";
  }
  render();
}

async function login() {
  const username = document.getElementById("username").value.trim();
  const password = document.getElementById("password").value.trim();
  try {
    const response = await APIClient.postEncrypted("/api/user/login", { username, password }, false);
    if (response.status.code !== 200) {
      toast("Error: " + response.data.message);
      go("login");
      return;
    }
    console.log("accesstoken " + response.data.accessToken);
    SessionStore.accessToken = response.data.accessToken;
    SessionStore.isLoggedIn = true;
    state.history = [];
    go("dashboard");
  } catch (_err) {
    toast("Something went wrong");
    go("login");
  }
}

async function signup() {
  const username = document.getElementById("username").value.trim();
  const password = document.getElementById("password").value.trim();
  try {
    const raw = await APIClient.postEncryptedRaw("/api/user/register", { username, password }, false);
    toast("User created" + raw);
    go("login");
  } catch (_err) {
    toast("You did something wrong");
  }
}

async function loadBalance() {
  try {
    const response = await APIClient.postEncrypted("/api/balance/view", null, true);
    if (response.status.code !== 200) {
      toast("Error: " + (response.data.message || "request failed"));
      return;
    }
    const el = document.getElementById("balanceText");
    if (el) el.textContent = "Your Balance is $" + response.data.balance;
  } catch (_err) {}
}

async function loadProfile() {
  try {
    const response = await APIClient.postEncrypted("/api/user/profile", null, true);
    if (response.status.code !== 200) {
      toast("Error: " + (response.data.message || "request failed"));
      return;
    }
    document.getElementById("pName").textContent = "Name:\t\t" + response.data.username;
    document.getElementById("pAccount").textContent = "Account Number:\t\t" + response.data.account_number;
    document.getElementById("pBalance").textContent = "Balance:\t\t$" + response.data.balance;
    document.getElementById("pAdmin").textContent = "Admin:\t\tNo";
  } catch (_err) {}
}

async function loadBeneficiaries() {
  try {
    const response = await APIClient.postEncrypted("/api/beneficiary/view", null, true);
    const list = document.getElementById("list");
    if (!list) return;
    if (response.status.code !== 200) {
      toast("Error: " + (response.data.message || "request failed"));
      return;
    }
    const rows = response.data || [];
    if (!rows.length) {
      list.innerHTML = "<p class='center'>You have no active benificiaries to show</p>";
      return;
    }
    const transfer = state.screen === "transferPicker";
    list.innerHTML = rows.map((row) => `
      <div class="card" data-account="${row.beneficiary_account_number}">
        <img src="${asset("person.jpg")}" alt="" />
        <div>
          <div>Account Number<br>${row.beneficiary_account_number}</div>
          ${transfer ? "" : `<div>Account Approved By Admin<br>${row.approved}</div>`}
        </div>
      </div>`).join("");
    if (transfer) {
      list.querySelectorAll(".card").forEach((card) => {
        card.onclick = () => go("sendMoney", { account: card.dataset.account });
      });
    }
  } catch (_err) {
    toast("Something went wrong");
  }
}

async function loadTransactions() {
  try {
    const response = await APIClient.postEncrypted("/api/transactions/view", null, true);
    const list = document.getElementById("list");
    if (!list) return;
    if (response.status.code !== 200) {
      toast("Error: " + (response.data.message || "request failed"));
      return;
    }
    const rows = response.data || [];
    if (!rows.length) {
      list.innerHTML = "<p class='center'>You have no record to show</p>";
      return;
    }
    list.innerHTML = rows.map((row) => `
      <div class="card">
        <img src="${asset("tick.jpg")}" alt="" />
        <div>
          <div>From Account Number: ${row.from_account}</div>
          <div>To Account Number: ${row.to_account}</div>
          <div>Amount Sent: $${row.amount}</div>
        </div>
      </div>`).join("");
  } catch (_err) {
    toast("Something went wrong");
  }
}

async function loadPending() {
  try {
    const raw = await APIClient.postEncryptedRaw("/api/beneficiary/pending", null, true);
    console.log("Pending Beneficiary " + raw);
    const response = JSON.parse(raw);
    const list = document.getElementById("list");
    if (!list) return;
    if (response.status.code !== 200) {
      toast("Error: " + (response.data.message || "request failed"));
      list.innerHTML = "<p class='center'>Requires Admin access or currently no records to show</p>";
      return;
    }
    const rows = response.data || [];
    if (!rows.length) {
      list.innerHTML = "<p class='center'>Requires Admin access or currently no records to show</p>";
      return;
    }
    list.innerHTML = rows.map((row) => `
      <div class="card" data-id="${row.id}">
        <img src="${asset("person.jpg")}" alt="" />
        <div>
          <div>Account Number: ${row.account_number}</div>
          <div>Benificiary Account Number: ${row.beneficiary_account_number}</div>
          <div>ID: ${row.id}</div>
        </div>
      </div>`).join("");
    list.querySelectorAll(".card").forEach((card) => {
      card.onclick = () => go("approve", { id: card.dataset.id });
    });
  } catch (_err) {
    toast("Something went wrong");
  }
}

async function addBeneficiary() {
  const account = document.getElementById("account").value.trim();
  try {
    const raw = await APIClient.postEncryptedRaw("/api/beneficiary/add", { account_number: account }, true);
    toast(raw);
    go("dashboard");
  } catch (_err) {
    toast("Something went wrong");
  }
}

async function approveBeneficiary() {
  const id = Number(document.getElementById("approveId").value);
  try {
    const raw = await APIClient.postEncryptedRaw("/api/beneficiary/approve", { id }, true);
    toast(raw);
    go("dashboard");
  } catch (_err) {
    toast("Something went wrong");
  }
}

async function resetPassword() {
  const oldPassword = document.getElementById("oldPassword").value.trim();
  const newPassword = document.getElementById("newPassword").value.trim();
  const confirmPassword = document.getElementById("confirmPassword").value.trim();
  if (newPassword !== confirmPassword) {
    toast("Something Entered Password is Different");
    return;
  }
  try {
    await APIClient.postEncryptedRaw("/api/user/change-password", { password: oldPassword, new_password: newPassword }, true);
    toast("Done");
    SessionStore.logout();
    go("login");
  } catch (_err) {
    toast("Something went wrong");
  }
}

async function sendMoney() {
  const account = document.getElementById("toAccount").value;
  const amount = document.getElementById("amount").value;
  const toAccount = Number(account);
  const value = Number(amount);
  if (!toAccount || !value) {
    toast("Invalid Input ");
    return;
  }
  try {
    const raw = await APIClient.postEncryptedRaw("/api/balance/transfer", { to_account: toAccount, amount: value }, true);
    console.log("Send Money " + raw);
    const response = JSON.parse(raw);
    if (response.status.code !== 200) {
      toast("Error: " + (response.data.message || "request failed"));
      return;
    }
    toast(raw);
    go("dashboard");
  } catch (_err) {
    toast("Something went wrong");
  }
}

async function authenticateThenSend() {
  toast("Authenticate to continue");
  const result = await window.dvb.promptTouchID("User fingerprint to Proceed");
  if (result.ok) {
    toast("Transfer Successful");
    await sendMoney();
  } else if (result.reason === "No fingerprint sensor") {
    toast("No fingerprint sensor");
    const btn = document.getElementById("sendBtn");
    if (btn) btn.style.visibility = "hidden";
  }
}

function header(title) {
  return `<button class="back" onclick="back()">Back</button><h1>${title}</h1>`;
}

function render() {
  const app = document.getElementById("app");
  const toastHtml = state.toast ? `<script>alert(${JSON.stringify(state.toast)});</script>` : "";
  if (state.toast) {
    const message = state.toast;
    state.toast = null;
    setTimeout(() => alert(message), 0);
  }

  if (state.screen === "splash") {
    app.innerHTML = `<div class="splash"><img src="${asset("poster.png")}" alt="" /><p>Insecure By Design</p></div>`;
    return;
  }

  if (state.screen === "home") {
    app.innerHTML = `<div class="screen cyan center">
      <img class="banner" src="${asset("bn.jpg")}" alt="" />
      <h1>Welcome to Vulnerable Bank</h1>
      <div class="row">
        <button onclick="go('login')">Login</button>
        <button onclick="go('signup')">Signup</button>
      </div>
      <input id="apiurl" value="${state.apiURL}" placeholder="API URL  e.g http://127.0.0.1:3000" oninput="state.apiURL=this.value" />
      <button class="${state.healthClass}" onclick="healthCheck()">${state.healthLabel}</button>
    </div>`;
    return;
  }

  if (state.screen === "login") {
    app.innerHTML = `<div class="screen">${header("LOGIN")}
      <input id="username" placeholder="Enter Username" />
      <input id="password" type="password" placeholder="Enter Password" />
      <button onclick="login()">Login</button>
    </div>`;
    return;
  }

  if (state.screen === "signup") {
    app.innerHTML = `<div class="screen">${header("SIGNUP")}
      <input id="username" placeholder="Enter Username" />
      <input id="password" type="password" placeholder="Enter Password" />
      <button onclick="signup()">Signup</button>
    </div>`;
    return;
  }

  if (state.screen === "dashboard") {
    const tiles = [
      ["Add Benificiary", "addbenif.png", "addBeneficiary"],
      ["View Benificiary", "benifc.png", "beneficiaries"],
      ["My Balance", "balance.png", "balance"],
      ["Transfer Money", "sends.jpg", "transferPicker"],
      ["Transactions", "transactn.png", "transactions"],
      ["Approve Benf", "appr.png", "pending"],
      ["Currency Rates", "rates.png", "currency"],
      ["Password Reset", "passrest.png", "reset"],
      ["My Profile", "addben.png", "profile"]
    ];
    app.innerHTML = `<div class="screen cyan">
      <div class="row" style="justify-content:space-between;align-items:center">
        <h1>DASHBOARD</h1>
        <button onclick="SessionStore.logout(); state.history=[]; go('home')">Logout</button>
      </div>
      <div class="grid">
        ${tiles.map(([label, img, screen]) => `<div class="tile" onclick="go('${screen}')"><img src="${asset(img)}" alt="" /><div>${label}</div></div>`).join("")}
      </div>
    </div>`;
    return;
  }

  if (state.screen === "balance") {
    app.innerHTML = `<div class="screen center">${header("")}
      <img src="${asset("wall.png")}" style="width:100%;max-height:155px;object-fit:contain" />
      <p id="balanceText"></p>
    </div>`;
    return;
  }

  if (state.screen === "profile") {
    app.innerHTML = `<div class="screen center">${header("")}
      <img src="${asset("myprofile.png")}" style="width:100%;max-height:155px;object-fit:contain" />
      <h1>My Profile</h1>
      <p id="pName"></p><p id="pAccount"></p><p id="pBalance"></p><p id="pAdmin">Admin:\t\tNo</p>
    </div>`;
    return;
  }

  if (state.screen === "addBeneficiary") {
    app.innerHTML = `<div class="screen shadow center">${header("")}
      <p>Enter Account Number</p>
      <input id="account" />
      <button onclick="addBeneficiary()">Add Benificiary</button>
    </div>`;
    return;
  }

  if (state.screen === "beneficiaries" || state.screen === "transferPicker") {
    app.innerHTML = `<div class="screen">${header(state.screen === "transferPicker" ? "Transfer Money" : "View Benificiary")}<div id="list"></div></div>`;
    return;
  }

  if (state.screen === "transactions") {
    app.innerHTML = `<div class="screen">${header("Transactions")}<div id="list"></div></div>`;
    return;
  }

  if (state.screen === "pending") {
    app.innerHTML = `<div class="screen">${header("Approve Benf")}<div id="list"></div></div>`;
    return;
  }

  if (state.screen === "approve") {
    app.innerHTML = `<div class="screen center">${header("")}
      <img src="${asset("person.jpg")}" width="89" />
      <p>${state.payload.id || ""}</p>
      <input id="approveId" placeholder="Enter Account ID Again" />
      <button onclick="approveBeneficiary()">Approve Benificiary </button>
    </div>`;
    return;
  }

  if (state.screen === "reset") {
    app.innerHTML = `<div class="screen">${header("PASSWORD RESET")}
      <input id="oldPassword" type="password" placeholder="Enter Old Password" />
      <input id="newPassword" type="password" placeholder="Enter New Password" />
      <input id="confirmPassword" type="password" placeholder="Enter Password Again" />
      <button onclick="resetPassword()">Login</button>
    </div>`;
    return;
  }

  if (state.screen === "sendMoney") {
    app.innerHTML = `<div class="screen shadow center">${header("")}
      <img src="${asset("person.jpg")}" width="89" />
      <p>${state.payload.account || ""}</p>
      <input id="toAccount" value="${state.payload.account || ""}" placeholder="Enter Account Number Again" />
      <input id="amount" placeholder="Enter Amount" />
      <button id="sendBtn" onclick="authenticateThenSend()">Send Money</button>
    </div>`;
    return;
  }

  if (state.screen === "currency") {
    const url = state.payload.url || "https://www.xe.com/";
    if (window.dvb && window.dvb.openCurrency) {
      window.dvb.openCurrency(url);
      app.innerHTML = `<div class="screen">${header("Currency Rates")}<p>Loading currency rates...</p></div>`;
      return;
    }
    app.innerHTML = `<div class="screen">${header("Currency Rates")}
      ${currencyView(url)}
    </div>`;
  }
}

window.addEventListener("DOMContentLoaded", () => {
  render();
  setTimeout(() => {
    state.screen = SessionStore.isLoggedIn ? "dashboard" : "home";
    render();
  }, 3000);
  if (window.dvb && window.dvb.onDeepLink) {
    window.dvb.onDeepLink(handleDeepLink);
  }
});
