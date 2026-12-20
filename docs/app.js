const GITHUB_REPO = 'strata-os/strataos';

const THEMES = {
  obsidian: '#2dd4bf',
  glacier: '#7dd3fc',
  moss: '#6ee7b7',
  paper: '#0f766e',
};

let currentTheme = 'obsidian';

const outputEl = document.getElementById('terminal-output');
const formEl = document.getElementById('terminal-form');
const inputEl = document.getElementById('terminal-input');
const themeLabel = document.getElementById('active-theme-label');

function printLine(text) {
  outputEl.textContent += text + '\n';
  outputEl.scrollTop = outputEl.scrollHeight;
}

function handleCommand(raw) {
  const cmd = raw.trim();
  if (!cmd) return;
  printLine('❯ ' + cmd);

  if (cmd === 'clear') {
    outputEl.textContent = '';
    return;
  }

  if (cmd === 'help') {
    printLine([
      'Available commands:',
      '  osctl doctor',
      '  osctl theme list',
      '  osctl theme apply <obsidian|glacier|moss|paper>',
      '  osctl reload',
      '  uname -a',
      '  clear',
    ].join('\n'));
    return;
  }

  if (cmd === 'osctl doctor') {
    printLine([
      'StrataOS System Diagnostics',
      '---------------------------',
      '  [OK  ] Kernel                 6.12.7-zen1-1-zen',
      '  [OK  ] Memory usage           418 MiB used / 16048 MiB total',
      '  [OK  ] zram (zstd)            /dev/zram0 zstd 8G active',
      '  [OK  ] earlyoom               active',
      '  [OK  ] UFW firewall           enabled via systemd',
      '  [OK  ] Root filesystem        btrfs (compress=zstd:3)',
      '  [OK  ] Failed systemd units   0 failed',
    ].join('\n'));
    return;
  }

  if (cmd === 'osctl theme list') {
    Object.keys(THEMES).forEach((name) => {
      printLine('  ' + name.padEnd(12) + (name === currentTheme ? ' * (active)' : ''));
    });
    return;
  }

  if (cmd.startsWith('osctl theme apply ')) {
    const next = cmd.replace('osctl theme apply ', '').trim();
    if (!THEMES[next]) {
      printLine("error: theme '" + next + "' not found. Try: obsidian, glacier, moss, paper");
      return;
    }
    currentTheme = next;
    document.documentElement.style.setProperty('--accent', THEMES[next]);
    themeLabel.textContent = 'theme: ' + next;
    printLine("Applied theme '" + next + "' from ~/.config/os-theme/theme.toml.");
    printLine('Reloaded Hyprland, Waybar, Kitty, Fuzzel, SwayNC, and swww.');
    return;
  }

  if (cmd === 'osctl reload') {
    printLine('Reloading StrataOS desktop components...');
    printLine('Done.');
    return;
  }

  if (cmd === 'uname -a') {
    printLine('Linux strataos 6.12.7-zen1-1-zen #1 ZEN SMP PREEMPT_DYNAMIC x86_64 GNU/Linux');
    return;
  }

  printLine("zsh: command not found: " + cmd + " (try 'help')");
}

printLine('Welcome to StrataOS Live Terminal Preview. Type "help" for commands.');
formEl.addEventListener('submit', (event) => {
  event.preventDefault();
  handleCommand(inputEl.value);
  inputEl.value = '';
});

async function loadLatestRelease() {
  const tagEl = document.getElementById('rel-tag');
  const dateEl = document.getElementById('rel-date');
  const sizeEl = document.getElementById('rel-size');
  const dlEl = document.getElementById('rel-download');
  const shaEl = document.getElementById('sha-cmd');

  try {
    const res = await fetch('https://api.github.com/repos/' + GITHUB_REPO + '/releases/latest');
    if (!res.ok) throw new Error('HTTP ' + res.status);
    const data = await res.json();
    const iso = (data.assets || []).find((a) => a.name.endsWith('.iso'));

    tagEl.textContent = data.tag_name || 'Latest';
    dateEl.textContent = data.published_at ? new Date(data.published_at).toISOString().slice(0, 10) : '—';
    if (iso) {
      sizeEl.textContent = (iso.size / (1024 * 1024 * 1024)).toFixed(2) + ' GiB';
      dlEl.href = iso.browser_download_url;
      dlEl.textContent = 'Download ' + iso.name;
      shaEl.textContent = 'sha256sum -c SHA256SUMS --ignore-missing';
    } else {
      dlEl.href = data.html_url;
      dlEl.textContent = 'Open Release Notes';
    }
  } catch {
    tagEl.textContent = 'No public release found yet';
    dateEl.textContent = 'Push to main to trigger CI';
    sizeEl.textContent = 'Built via mkarchiso';
    dlEl.href = 'https://github.com/' + GITHUB_REPO + '/releases';
    dlEl.textContent = 'Open GitHub Releases';
  }
}

document.querySelectorAll('.copy-btn').forEach((btn) => {
  btn.addEventListener('click', async () => {
    const target = document.getElementById(btn.dataset.copy);
    if (!target) return;
    await navigator.clipboard.writeText(target.textContent);
    const prev = btn.textContent;
    btn.textContent = 'Copied';
    setTimeout(() => { btn.textContent = prev; }, 1400);
  });
});

document.getElementById('copy-sha').addEventListener('click', async (event) => {
  const text = document.getElementById('sha-cmd').textContent;
  await navigator.clipboard.writeText(text);
  const btn = event.currentTarget;
  btn.textContent = 'Copied';
  setTimeout(() => { btn.textContent = 'Copy SHA256 Check'; }, 1400);
});

loadLatestRelease();
