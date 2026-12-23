const EncryptDecrypt = {
  secret: "amazing",
  operate(input) {
    let result = "";
    for (let i = 0; i < input.length; i++) {
      result += String.fromCharCode(input.charCodeAt(i) ^ this.secret.charCodeAt(i % this.secret.length));
    }
    return result;
  },
  encrypt(input) {
    return btoa(this.operate(input));
  },
  decrypt(input) {
    return this.operate(atob(input));
  }
};
