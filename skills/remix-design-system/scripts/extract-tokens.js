// extract-tokens.js: collect a page's design tokens from the rendered DOM.
//
// Run it inside the page, after scrolling to the bottom so lazy sections render:
//   - Browser tools:  paste the file's contents into a JavaScript-exec call.
//   - Playwright:     const report = await page.evaluate(fs.readFileSync(path, 'utf8'));
//   - DevTools:       paste into the console.
// The script is one expression and returns a plain object; JSON.stringify it to save.
//
// It only reads the page. It sends nothing anywhere.
(() => {
  const MAX_NODES = 6000;
  const all = [...document.querySelectorAll('body *')].slice(0, MAX_NODES);
  const visible = all.filter((el) => {
    const r = el.getBoundingClientRect();
    const s = getComputedStyle(el);
    return r.width > 0 && r.height > 0 && s.visibility !== 'hidden' && s.display !== 'none';
  });

  const tally = () => new Map();
  const bump = (m, k, n = 1) => { if (k != null && k !== '') m.set(k, (m.get(k) || 0) + n); };
  const top = (m, n = 20) => [...m.entries()].sort((a, b) => b[1] - a[1]).slice(0, n)
    .map(([value, count]) => ({ value, count }));

  // Colour helpers, for contrast.
  const parseRGB = (c) => {
    const m = c && c.match(/rgba?\(([^)]+)\)/);
    if (!m) return null;
    const p = m[1].split(/[ ,/]+/).filter(Boolean).map(Number);
    return { r: p[0], g: p[1], b: p[2], a: p.length > 3 ? p[3] : 1 };
  };
  const lum = ({ r, g, b }) => {
    const f = (v) => { v /= 255; return v <= 0.03928 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4; };
    return 0.2126 * f(r) + 0.7152 * f(g) + 0.0722 * f(b);
  };
  const contrast = (a, b) => {
    const [l1, l2] = [lum(a), lum(b)].sort((x, y) => y - x);
    return Math.round(((l1 + 0.05) / (l2 + 0.05)) * 100) / 100;
  };
  const bgOf = (el) => {
    for (let n = el; n; n = n.parentElement) {
      const c = parseRGB(getComputedStyle(n).backgroundColor);
      if (c && c.a > 0.5) return c;
    }
    return { r: 255, g: 255, b: 255, a: 1 };
  };

  // 1. CSS custom properties declared on :root (same-origin sheets only).
  const rootVars = {};
  for (const sheet of document.styleSheets) {
    let rules;
    try { rules = sheet.cssRules; } catch { continue; } // cross-origin sheet
    for (const rule of rules || []) {
      if (rule.selectorText && /(^|,)\s*(:root|html)\b/.test(rule.selectorText)) {
        for (const prop of rule.style) {
          if (prop.startsWith('--')) rootVars[prop] = rule.style.getPropertyValue(prop).trim();
        }
      }
    }
  }

  // Cross-origin sheets hide their rules. Chromium lists custom properties in the
  // computed style of <html>, so fall back to that when the sheets gave nothing.
  if (Object.keys(rootVars).length === 0) {
    const cs = getComputedStyle(document.documentElement);
    for (const prop of cs) {
      if (prop.startsWith('--')) rootVars[prop] = cs.getPropertyValue(prop).trim();
    }
  }

  // 2. Frequency tallies across visible elements.
  const colors = tally(), bgs = tally(), borders = tally(), fonts = tally(),
    sizes = tally(), weights = tally(), lineHeights = tally(), letterSpacing = tally(),
    spacing = tally(), gaps = tally(), radii = tally(), shadows = tally(),
    transitions = tally(), maxWidths = tally();

  for (const el of visible) {
    const s = getComputedStyle(el);
    const hasText = [...el.childNodes].some((n) => n.nodeType === 3 && n.textContent.trim());
    if (hasText) {
      bump(colors, s.color);
      bump(fonts, s.fontFamily.split(',')[0].replace(/["']/g, '').trim());
      bump(sizes, s.fontSize);
      bump(weights, s.fontWeight);
      bump(lineHeights, `${s.fontSize} / ${s.lineHeight}`);
      if (s.letterSpacing !== 'normal') bump(letterSpacing, `${s.fontSize} → ${s.letterSpacing}`);
    }
    if (parseRGB(s.backgroundColor)?.a > 0) bump(bgs, s.backgroundColor);
    if (parseFloat(s.borderTopWidth) > 0 && s.borderTopStyle !== 'none') {
      bump(borders, `${s.borderTopWidth} ${s.borderTopStyle} ${s.borderTopColor}`);
    }
    for (const p of ['paddingTop', 'paddingRight', 'paddingBottom', 'paddingLeft',
      'marginTop', 'marginBottom']) {
      const v = s[p];
      if (v && v !== '0px' && !v.startsWith('-')) bump(spacing, v);
    }
    if (s.rowGap && s.rowGap !== 'normal' && s.rowGap !== '0px') bump(gaps, s.rowGap);
    if (s.columnGap && s.columnGap !== 'normal' && s.columnGap !== '0px') bump(gaps, s.columnGap);
    if (s.borderTopLeftRadius !== '0px') bump(radii, s.borderTopLeftRadius);
    if (s.boxShadow !== 'none') bump(shadows, s.boxShadow);
    if (s.transitionDuration !== '0s') {
      bump(transitions, `${s.transitionProperty} ${s.transitionDuration} ${s.transitionTimingFunction}`);
    }
    if (s.maxWidth !== 'none' && el.getBoundingClientRect().width > 600) bump(maxWidths, s.maxWidth);
  }

  // 3. Computed specs of representative components.
  const pick = [
    'width', 'height', 'padding', 'fontFamily', 'fontSize', 'fontWeight', 'lineHeight',
    'letterSpacing', 'color', 'backgroundColor', 'border', 'borderRadius', 'boxShadow',
    'transition', 'textTransform', 'gap', 'display', 'gridTemplateColumns', 'maxWidth',
  ];
  const spec = (el) => {
    if (!el) return null;
    const s = getComputedStyle(el);
    const r = el.getBoundingClientRect();
    const o = { selector: el.tagName.toLowerCase() + (el.className && typeof el.className === 'string'
      ? '.' + el.className.trim().split(/\s+/).slice(0, 3).join('.') : ''),
      text: (el.textContent || '').trim().slice(0, 40), box: `${Math.round(r.width)}×${Math.round(r.height)}` };
    for (const k of pick) o[k] = s[k];
    return o;
  };
  const first = (sel) => visible.find((el) => el.matches(sel));
  const many = (sel, n = 4) => visible.filter((el) => el.matches(sel)).slice(0, n).map(spec);
  const components = {
    body: spec(document.body),
    h1: spec(first('h1')), h2: spec(first('h2')), h3: spec(first('h3')),
    p: spec(first('main p, p')), link: spec(first('main a, a')),
    buttons: many('button, a[class*="button" i], a[class*="btn" i], [role="button"]', 6),
    inputs: many('input:not([type="hidden"]), textarea, select', 3),
    nav: spec(first('header, nav')),
    footer: spec(first('footer')),
    cards: many('[class*="card" i], article, li[class*="item" i]', 4),
    code: spec(first('pre, code')),
    sections: visible.filter((el) => el.matches('main > section, body > section, main > div > section'))
      .slice(0, 12).map((el) => ({ ...spec(el), heading: el.querySelector('h1,h2,h3')?.textContent?.trim().slice(0, 50) })),
  };

  // 4. Contrast of the most common text colour on its background, for low pairs.
  const lowContrast = [];
  for (const el of visible.slice(0, 2500)) {
    const hasText = [...el.childNodes].some((n) => n.nodeType === 3 && n.textContent.trim());
    if (!hasText) continue;
    const s = getComputedStyle(el);
    const fg = parseRGB(s.color);
    if (!fg) continue;
    const ratio = contrast(fg, bgOf(el));
    const large = parseFloat(s.fontSize) >= 24 || (parseFloat(s.fontSize) >= 18.66 && +s.fontWeight >= 700);
    if (ratio < (large ? 3 : 4.5)) {
      lowContrast.push({ text: el.textContent.trim().slice(0, 30), color: s.color, ratio, fontSize: s.fontSize });
    }
    if (lowContrast.length >= 15) break;
  }

  // 5. Media and motion facts.
  const media = {
    images: document.images.length,
    svgs: document.querySelectorAll('svg').length,
    videos: document.querySelectorAll('video').length,
    canvases: document.querySelectorAll('canvas').length,
    usesScrollTimeline: [...visible].some((el) => getComputedStyle(el).animationTimeline
      && getComputedStyle(el).animationTimeline !== 'auto'),
  };

  return {
    url: location.href,
    viewport: `${innerWidth}×${innerHeight}`,
    pageHeight: document.documentElement.scrollHeight,
    elementsScanned: visible.length,
    rootVars,
    colors: { text: top(colors), backgrounds: top(bgs), borders: top(borders, 12) },
    type: {
      families: top(fonts, 8), sizes: top(sizes, 16), weights: top(weights, 8),
      lineHeights: top(lineHeights, 16), letterSpacing: top(letterSpacing, 10),
    },
    space: { spacing: top(spacing, 24), gaps: top(gaps, 12), maxWidths: top(maxWidths, 8) },
    shape: { radii: top(radii, 12), shadows: top(shadows, 10) },
    motion: top(transitions, 10),
    components,
    lowContrast,
    media,
  };
})()
