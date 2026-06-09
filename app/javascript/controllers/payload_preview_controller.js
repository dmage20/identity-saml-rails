import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["ial", "aal", "xml"]

  connect() {
    this.update()
  }

  update() {
    const ial = this.ialTarget.value;
    const aal = this.aalTarget.value;

    let ialNamespace = "";
    if (ial === '1' || ial === 'step-up') {
      ialNamespace = "http://idmanagement.gov/ns/assurance/ial/1";
    } else if (ial === '2') {
      ialNamespace = "http://idmanagement.gov/ns/assurance/ial/2";
    } else {
      ialNamespace = `http://idmanagement.gov/ns/assurance/ial/${ial}`;
    }

    let aalNamespace = "";
    if (aal === '2') {
      aalNamespace = "http://idmanagement.gov/ns/assurance/aal/2";
    } else if (aal === '2-phishing_resistant') {
      aalNamespace = "http://idmanagement.gov/ns/assurance/aal/2?phishing_resistant=true";
    } else if (aal === '2-hspd12') {
      aalNamespace = "http://idmanagement.gov/ns/assurance/aal/2?hspd12=true";
    }

    let xml = `<samlp:RequestedAuthnContext Comparison="exact">
  <saml:AuthnContextClassRef>
    ${ialNamespace}
  </saml:AuthnContextClassRef>`;

    if (aalNamespace !== "") {
      xml += `
  <saml:AuthnContextClassRef>
    ${aalNamespace}
  </saml:AuthnContextClassRef>`;
    }

    xml += `\n</samlp:RequestedAuthnContext>`;

    this.xmlTarget.textContent = xml.trim();
  }
}
