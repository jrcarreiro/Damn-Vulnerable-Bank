const SessionStore = {
  get apiURL() { return localStorage.getItem("apiurl"); },
  set apiURL(value) { localStorage.setItem("apiurl", value); },
  get accessToken() { return localStorage.getItem("accesstoken"); },
  set accessToken(value) { localStorage.setItem("accesstoken", value); },
  get isLoggedIn() { return localStorage.getItem("isloggedin") === "true"; },
  set isLoggedIn(value) { localStorage.setItem("isloggedin", value ? "true" : "false"); },
  logout() { this.isLoggedIn = false; }
};

const APIClient = {
  endpoint(path) {
    if (!SessionStore.apiURL) throw new Error("missing url");
    return SessionStore.apiURL + path;
  },
  async healthCheck() {
    const response = await fetch(this.endpoint("/api/health/check"));
    return response.ok;
  },
  async postEncryptedRaw(path, body, authorized) {
    const headers = { "Content-Type": "application/json" };
    if (authorized && SessionStore.accessToken) {
      headers.Authorization = "Bearer " + SessionStore.accessToken;
    }
    const payload = body ? { enc_data: EncryptDecrypt.encrypt(JSON.stringify(body)) } : undefined;
    const response = await fetch(this.endpoint(path), {
      method: "POST",
      headers,
      body: payload ? JSON.stringify(payload) : undefined
    });
    const wrapper = await response.json();
    const decrypted = EncryptDecrypt.decrypt(wrapper.enc_data);
    console.log("DECRYPTING: " + decrypted);
    return decrypted;
  },
  async postEncrypted(path, body, authorized) {
    return JSON.parse(await this.postEncryptedRaw(path, body, authorized));
  }
};
