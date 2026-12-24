// Caso con seme fisso: lo stesso spartito dà sempre lo stesso file.
export function seeded(seed) {
  let a = typeof seed === 'number' ? seed >>> 0 : hash(seed);
  const next = () => {
    a = a + 0x6D2B79F5 >>> 0;
    let t = a;
    t = Math.imul(t ^ t >>> 15, t | 1);
    t ^= t + Math.imul(t ^ t >>> 7, t | 61);
    return ((t ^ t >>> 14) >>> 0) / 4294967296;
  };
  // Gaussiana tagliata a due volte e mezzo lo scarto: una mano umana sbaglia poco, mai tantissimo.
  next.gauss = spread => {
    const g = Math.sqrt(-2 * Math.log(1 - next())) * Math.cos(2 * Math.PI * next());
    return Math.max(-2.5, Math.min(2.5, g)) * spread;
  };
  next.between = (low, high) => low + (high - low) * next();
  return next;
}

function hash(text) {
  let h = 2166136261;
  for (let i = 0; i < text.length; i++) h = Math.imul(h ^ text.charCodeAt(i), 16777619);
  return h >>> 0;
}
