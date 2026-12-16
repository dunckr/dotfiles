Phoenix.set({
  daemon: false,
  openAtLogin: true,
});

// An app left running with no window (closed with cmd+w) gets `open -a`, which reopens one like a Dock click
const bindLaunch = (appName, key, modifiers) =>
  Key.on(key, modifiers, () => {
    const app = App.launch(appName);
    if (!app.windows().some((w) => w.isNormal())) {
      Task.run('/usr/bin/open', ['-a', appName]);
      return;
    }
    app.isActive() ? app.hide() : app.focus();
  });

// Cycle through the windows (hidden and minimized ones too) of every running instance of an app (one per
// profile, and the agent browsers' own Chromes), starting from the last one used.
// Instances with no window of their own (only helper windows) are passed over.
// `launch`: start the app when none runs.
const bindCycle = (appName, key, modifiers, { launch = true } = {}) => {
  let lastId = 0;
  Key.on(key, modifiers, () => {
    const windows = App.all()
      .filter((a) => a.name() === appName)
      .sort((a, b) => a.processIdentifier() - b.processIdentifier())
      .flatMap((a) => a.windows().filter((w) => w.isNormal()))
      .sort((a, b) => a.app().processIdentifier() - b.app().processIdentifier() || a.hash() - b.hash());
    if (!windows.length) {
      if (launch) App.launch(appName).focus();
      return;
    }
    const focused = Window.focused();
    const at = focused ? windows.findIndex((w) => w.isEqual(focused)) : -1;
    if (at !== -1 && windows.length === 1) {
      windows[0].app().hide();
      return;
    }
    const last = windows.findIndex((w) => w.hash() === lastId);
    const next = at !== -1 ? windows[(at + 1) % windows.length] : windows[Math.max(last, 0)];
    lastId = next.hash();
    next.app().show();
    if (next.isMinimized()) next.unminimize();
    next.focus();
  });
};

bindCycle('Firefox', 'c', ['cmd', 'shift']);
bindCycle('Google Chrome', 'c', ['alt', 'shift'], { launch: false });
bindLaunch('Safari', 'c', ['cmd', 'ctrl']);
bindLaunch('Notes', 'n', ['alt', 'shift']);
bindLaunch('Slack', 'm', ['alt', 'shift']);
bindLaunch('Microsoft Teams', 'm', ['alt', 'ctrl']);
bindLaunch('Spotify', 'p', ['alt', 'shift']);
bindLaunch('Claude', 'u', ['cmd']);
bindLaunch('ChatGPT', 'y', ['cmd']);
bindLaunch('Herdr', 't', ['cmd', 'shift']);
bindLaunch('Terminal', 't', ['alt', 'shift']);
bindLaunch('Podcasts', 'p', ['alt', 'ctrl']);
bindLaunch('Simulator', 'i', ['cmd', 'shift']);

Key.on('3', ['cmd', 'alt'], () => {
  Task.run('/bin/zsh', ['-lc', '/Users/d/src/screenshot/command.sh'])
});

Key.on('l', ['ctrl', 'alt', 'cmd'], () => {
  Task.run('/bin/zsh', ['-lc', '/Users/d/dotfiles/bin/lock'])
});

// Prevent cmd + m from minimizing window
Key.on('m', ['cmd'], () => {
  // Do nothing - just intercept the key
});

const maximise = (key) => {
  Key.on(key, ['cmd', 'ctrl'], () => {
    const win = Window.focused();
    if (win) {
      const parent = win.screen().flippedVisibleFrame();
      win.setFrame(parent);
    }
  });
};

const center = (key, point, size) => {
  Key.on(key, ['cmd', 'ctrl'], () => {
    const win = Window.focused();
    if (win) {
      const { width, height } = win.screen().flippedVisibleFrame();
      win.setFrame({
        x: width * point,
        y: height * point,
        width: width * size,
        height: height * size,
      });
    }
  });
};

maximise('=');
center('-', 0.01, 0.98);
center('0', 0.025, 0.95);
center('9', 0.05, 0.9);
center('8', 0.1, 0.8);
center('7', 0.15, 0.7);
center('6', 0.2, 0.6);
center('5', 0.25, 0.5);
center('4', 0.3, 0.4);
center('3', 0.35, 0.3);
center('2', 0.4, 0.2);
center('1', 0.45, 0.1);

const move = (key, cb) => {
  Key.on(key, ['shift', 'cmd'], () => {
    const win = Window.focused();
    if (win) {
      const { width, height } = win.screen().flippedVisibleFrame();
      const frame = cb({ width, height });
      win.setFrame(frame);
    }
  });
};

move('1', ({ width, height }) => ({
  x: 0,
  y: 0,
  width: width * 0.5,
  height,
}));
move('2', ({ width, height }) => ({
  x: width * 0.5,
  y: 0,
  width: width * 0.5,
  height,
}));
move('3', ({ width, height }) => ({
  x: 0,
  y: 0,
  width,
  height: height * 0.5,
}));
move('4', ({ width, height }) => ({
  x: 0,
  y: height * 0.5,
  width,
  height: height * 0.5,
}));
move('5', ({ width, height }) => ({
  x: 0,
  y: 0,
  width: width * 0.5,
  height: height * 0.5,
}));
move('6', ({ width, height }) => ({
  x: width * 0.5,
  y: 0,
  width: width * 0.5,
  height: height * 0.5,
}));
move('7', ({ width, height }) => ({
  x: 0,
  y: height * 0.5,
  width: width * 0.5,
  height: height * 0.5,
}));
move('8', ({ width, height }) => ({
  x: width * 0.5,
  y: height * 0.5,
  width: width * 0.5,
  height: height * 0.5,
}));
move('9', ({ width, height }) => ({
  x: 0,
  y: 0,
  width: width * (1 / 3),
  height,
}));
move('0', ({ width, height }) => ({
  x: width * (2 / 3),
  y: 0,
  width: width * (1 / 3),
  height,
}));
move('j', ({ width, height }) => ({
  x: width * 0.75,
  y: height * 0.75,
  width: width * 0.25,
  height: height * 0.25,
}));

Key.on('1', ['ctrl', 'cmd', 'alt'], () => {
  const win = Window.focused();
  if (win) {
    const { width, height } = win.screen().flippedVisibleFrame();
    const iterm = App.launch('iTerm');
    const chrome = App.launch('Google Chrome');
    iterm.mainWindow().setFrame({
      x: 0,
      y: 0,
      width: width * (2 / 3),
      height,
    });
    chrome.mainWindow().setFrame({
      x: width * (2 / 3),
      y: 0,
      width: width * (1 / 3),
      height,
    });
    iterm.focus();
  }
});

const frameRatio = (a, b) => {
  const widthRatio = b.width / a.width;
  const heightRatio = b.height / a.height;
  return ({ width, height, x, y }) => {
    width = Math.round(width * widthRatio);
    height = Math.round(height * heightRatio);
    x = Math.round(b.x + (x - a.x) * widthRatio);
    y = Math.round(b.y + (y - a.y) * heightRatio);
    return { width, height, x, y };
  };
};

Key.on('tab', ['cmd', 'ctrl'], () => {
  const win = Window.focused();
  if (!win) {
    return;
  }

  const oldScreen = win.screen();
  const newScreen = oldScreen.next();

  if (oldScreen.isEqual(newScreen)) {
    return;
  }

  const ratio = frameRatio(
    oldScreen.flippedVisibleFrame(),
    newScreen.flippedVisibleFrame()
  );

  win.setFrame(ratio(win.frame()));
});

let lastQuitTimestamp = 0;
const DOUBLE_KEY_INTERVAL = 250;

Key.on('q', ['cmd'], () => {
  const timestamp = Date.now();

  if (timestamp - lastQuitTimestamp <= DOUBLE_KEY_INTERVAL) {
    lastQuitTimestamp = 0;
    const app = App.focused();

    if (!app) return;
    app.terminate();
  } else {
    lastQuitTimestamp = timestamp;
  }
});

