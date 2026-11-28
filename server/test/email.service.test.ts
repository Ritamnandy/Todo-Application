import assert from "node:assert/strict";
import test from "node:test";
import { passwordChangedTemplate, resetPasswordTemplate, verifyEmailTemplate, welcomeTemplate } from "../src/infrastructure/email/email.templetes.js";

test("email templates include their intended recipient details and content", () => {
    assert.match(welcomeTemplate("Sam"), /Sam/);
    assert.match(verifyEmailTemplate("123456", "Sam", 5), /123456/);
    assert.match(resetPasswordTemplate("https:\/\/example.com\/reset", "Sam"), /example.com/);
    assert.match(passwordChangedTemplate("Sam"), /Sam/);
});
