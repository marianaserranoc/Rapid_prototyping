// Sign in / create account / forgot password / set new password — one component for goers and owners (R16, R11).
// Uses Supabase Auth (email + password). Confirmation and reset emails are sent by Supabase through Brevo SMTP.
// mountAuth(el, { back: 'profile.html', onSignedIn: user => … })
function mountAuth(el, opts) {
  const back = opts.back || location.pathname.split('/').pop() || 'index.html';
  let mode = 'in';
  el.innerHTML = `
    <div class="seg" style="margin-bottom:16px">
      <button type="button" data-mode="in" data-t="signIn"></button>
      <button type="button" data-mode="up" data-t="signUp"></button>
    </div>
    <form class="authForm" novalidate>
      <div class="field"><label data-t="emailLabel"></label><input name="email" type="email" autocomplete="email" required></div>
      <div class="field pw"><label data-t="passwordLabel"></label><input name="password" type="password" autocomplete="current-password" minlength="8" required>
        <p class="hint" data-t="passwordHint"></p></div>
      <button class="go" type="submit"></button>
      <button class="btn forgotBtn" type="button" style="margin-top:12px" data-t="forgot"></button>
    </form>
    <form class="resetForm" hidden>
      <div class="field"><label data-t="newPassword"></label><input name="np" type="password" autocomplete="new-password" minlength="8" required>
        <p class="hint" data-t="passwordHint"></p></div>
      <button class="go" type="submit" data-t="setPassword"></button>
    </form>
    <div class="authMsg notice warn" role="status" hidden></div>`;
  const $$ = s => el.querySelector(s);
  const msg = (key, vars, kind = 'warn') => { const m = $$('.authMsg'); m.className = 'authMsg notice ' + kind; m.textContent = t(key, vars); m.hidden = false; };
  function setMode(m) {
    mode = m;
    el.querySelectorAll('[data-mode]').forEach(b => b.setAttribute('aria-pressed', b.dataset.mode === m));
    $$('.authForm .go').textContent = t(m === 'in' ? 'signIn' : m === 'up' ? 'signUp' : 'sendReset');
    $$('.pw').hidden = m === 'forgot'; $$('.forgotBtn').hidden = m !== 'in';
    $$('input[name=password]').autocomplete = m === 'up' ? 'new-password' : 'current-password';
    $$('.authMsg').hidden = true;
  }
  el.querySelectorAll('[data-mode]').forEach(b => b.onclick = () => setMode(b.dataset.mode));
  $$('.forgotBtn').onclick = () => setMode('forgot');
  $$('.authForm').onsubmit = async e => {
    e.preventDefault();
    const email = $$('input[name=email]').value.trim(), password = $$('input[name=password]').value;
    if (!/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(email)) return msg('invalid_email');
    if (mode !== 'forgot' && password.length < 8) return msg('auth_weak');
    const btn = $$('.authForm .go'); btn.disabled = true;
    try {
      if (mode === 'in') {
        const { data, error } = await db.auth.signInWithPassword({ email, password });
        if (error) return msg(authCode(error));
        opts.onSignedIn?.(data.user);
      } else if (mode === 'up') {
        const { data, error } = await db.auth.signUp({ email, password, options: { emailRedirectTo: appUrl(back) } });
        if (error) return msg(authCode(error));
        if (data.session) opts.onSignedIn?.(data.user);          // email confirmation turned off
        else msg('checkEmail', { email }, 'ok');                  // confirmation email sent
      } else {
        await db.auth.resetPasswordForEmail(email, { redirectTo: appUrl(back) });
        msg('resetSent', { email }, 'ok');
      }
    } finally { btn.disabled = false; }
  };
  // Arriving from the reset-password email: ask for the new password.
  db.auth.onAuthStateChange((event) => {
    if (event === 'PASSWORD_RECOVERY') { $$('.authForm').hidden = true; el.querySelector('.seg').hidden = true; $$('.resetForm').hidden = false; }
  });
  $$('.resetForm').onsubmit = async e => {
    e.preventDefault();
    const { data, error } = await db.auth.updateUser({ password: $$('input[name=np]').value });
    if (error) return msg(authCode(error));
    msg('passwordSaved', {}, 'ok'); opts.onSignedIn?.(data.user);
  };
  applyLang(); setMode('in');
  return { relabel: () => { applyLang(); setMode(mode); } };
}
