// Runs before the page (plan_phone.json): writes down what the browser was asked for, and what it answered. fakeCalls() reads it.
(() => {
    const real = navigator.vibrate.bind(navigator);
    let calls = [];
    navigator.vibrate = (list) => { const ok = real(list); calls.push(JSON.stringify(list) + (ok ? '' : ' refused')); return ok; };
    window.fakeCalls = (what) => { const all = calls; calls = []; return what + ': ' + (all.length ? all.join('  ') : 'nothing'); };
})();
