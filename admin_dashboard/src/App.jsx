import { useEffect, useState } from 'react'

// ---- Mock backend (replace with fetch + socket.io-client later) ----
const GROUPS = ['O-', 'O+', 'A-', 'A+', 'B-', 'B+', 'AB+']
const BANKS = [
  { id: 'abu', en: 'Abu El-Reesh Bank', ar: 'بنك أبو الريش', lat: 30.03, lng: 31.23, sync: 2, paper: false, stock: [3, 22, 1, 14, 2, 9, 4], kneg: 18 },
  { id: 'nbts', en: 'NBTS Cairo', ar: 'المركز القومي - القاهرة', lat: 30.06, lng: 31.28, sync: 5, paper: false, stock: [6, 31, 2, 19, 1, 12, 5], kneg: 4 },
  { id: 'giza', en: 'Giza Regional', ar: 'بنك الجيزة الإقليمي', lat: 30.0, lng: 31.13, sync: 52, paper: true, stock: [0, 8, 0, 5, null, 3, 1], kneg: 6 },
  { id: 'alex', en: 'Alexandria Center', ar: 'مركز الإسكندرية', lat: 31.2, lng: 29.92, sync: 30, paper: true, stock: [2, 17, 1, 11, 0, 6, 2], kneg: 9 },
  { id: 'assiut', en: 'Assiut University', ar: 'جامعة أسيوط', lat: 27.18, lng: 31.18, sync: 8, paper: false, stock: [1, 12, 0, 7, 1, 4, 1], kneg: 7 },
  { id: 'mansoura', en: 'Mansoura Center', ar: 'مركز المنصورة', lat: 31.04, lng: 31.38, sync: 3, paper: false, stock: [4, 20, 1, 10, 2, 8, 3], kneg: 11 },
]
const SHORTAGES0 = [
  { id: 'S-31', bank: 'giza', group: 'O-', need: 'O− K− E−', patient: 'Omar Khaled', patientAr: 'عمر خالد', status: 'open', hrs: 3 },
  { id: 'S-30', bank: 'nbts', group: 'O+', need: 'O+ K−', patient: 'Mariam Adel', patientAr: 'مريم عادل', status: 'escalated', hrs: 9 },
  { id: 'S-28', bank: 'alex', group: 'B-', need: 'B− c+ e+', patient: 'Nour Sameh', patientAr: 'نور سامح', status: 'resolved', hrs: 30 },
]
const AUDIT0 = [
  { who: 'Dr. Hala Mostafa', whoAr: 'د. هالة مصطفى', what: 'approved U-7001 for P-1203', whatAr: 'وافقت على U-7001 للمريض P-1203', note: '', t: '09:42' },
  { who: 'Dr. Karim Fathy', whoAr: 'د. كريم فتحي', what: 'rejected U-6110 for P-1042', whatAr: 'رفض U-6110 للمريض P-1042', note: 'Kell positive, patient has anti-K', noteAr: 'الوحدة موجبة Kell والمريض لديه anti-K', t: '08:15' },
]
// Weekly demand forecast (units) for Greater Cairo, with 80% interval
const FORECAST = [
  [41, 36, 47], [44, 38, 50], [43, 37, 50], [48, 41, 56], [52, 44, 61], [50, 42, 59], [55, 46, 65], [58, 48, 69],
]
const STOCK_LINE = 46

const S = {
  overview: ['Overview', 'نظرة عامة'], map: ['Stock map', 'خريطة المخزون'], shortages: ['Shortages', 'حالات النقص'],
  forecast: ['Demand forecast', 'توقع الطلب'], audit: ['Decisions log', 'سجل القرارات'],
  open: ['Open shortages', 'نقص مفتوح'], pending: ['Allocations waiting for a doctor', 'وحدات بانتظار الطبيب'],
  stale: ['Banks without recent data', 'بنوك بلا بيانات حديثة'], total: ['Units in stock', 'وحدات في المخزون'],
  live: ['Live updates', 'تحديثات مباشرة'], bank: ['Bank', 'البنك'], updated: ['Last update', 'آخر تحديث'],
  hago: ['%h ago', 'منذ %h ساعة'], nodata: ['no report', 'لا يوجد تقرير'], paper: ['paper-based', 'ورقي'],
  kneg: ['Kell-negative', 'سالب Kell'], need: ['Needed', 'المطلوب'], patient: ['Patient', 'المريض'], status: ['Status', 'الحالة'],
  s_open: ['Open', 'مفتوح'], s_escalated: ['Escalated', 'مُصعّد'], s_resolved: ['Resolved', 'تم الحل'],
  escalate: ['Escalate to region', 'تصعيد للإقليم'], resolve: ['Mark resolved', 'تحديد كمحلول'],
  nearby: ['Compatible stock nearby', 'مخزون متوافق قريب'],
  fc_title: ['Greater Cairo, next 8 weeks', 'القاهرة الكبرى، الأسابيع الثمانية القادمة'],
  fc_note: ['Shaded band: likely range. Dashed line: current weekly supply. Weeks above the line are where a donor drive helps.',
    'المنطقة المظللة: النطاق المرجح. الخط المتقطع: الإمداد الأسبوعي الحالي. الأسابيع فوق الخط تحتاج حملة تبرع.'],
  drive: ['Plan donor drive before week %w', 'خطط لحملة تبرع قبل الأسبوع %w'], wk: ['W', 'أ'],
  who: ['Who', 'من'], action: ['Decision', 'القرار'], comment: ['Comment', 'التعليق'], time: ['Time', 'الوقت'],
  low: ['low', 'منخفض'], missing: ['Some banks report late. Numbers may be incomplete.', 'بعض البنوك تتأخر في التقارير. قد تكون الأرقام ناقصة.'],
  none: ['Nothing new yet.', 'لا جديد بعد.'],
}

const LIVE_SCRIPT = [
  { type: 'shortage', en: 'Kell-negative O+ below 5 units at NBTS Cairo', ar: 'وحدات O موجب سالبة Kell أقل من 5 في المركز القومي' },
  { type: 'approved', en: 'Dr. Hala approved U-5531 for Mariam Adel', ar: 'د. هالة وافقت على U-5531 لمريم عادل' },
  { type: 'inventory', en: 'Mansoura Center synced 12 new units', ar: 'مركز المنصورة أضاف 12 وحدة' },
  { type: 'changed', en: 'Appointment moved for Salma Adel', ar: 'تغيير موعد سلمى عادل' },
]

export default function App() {
  const [lang, setLang] = useState('en')
  const [page, setPage] = useState('overview')
  const [shortages, setShortages] = useState(SHORTAGES0)
  const [events, setEvents] = useState([])
  const ar = lang === 'ar'
  const t = (k, map = {}) => Object.entries(map).reduce((s, [a, b]) => s.replace('%' + a, b), S[k][ar ? 1 : 0])
  const L = (o, k = '') => (ar ? o[k + 'ar'] ?? o[k + 'Ar'] : o[k + 'en'] ?? o[k]) // bilingual field

  useEffect(() => { document.documentElement.dir = ar ? 'rtl' : 'ltr'; document.documentElement.lang = lang }, [ar, lang])

  // Fake Socket.IO feed
  useEffect(() => {
    let i = 0
    const push = () => setEvents(e => [{ ...LIVE_SCRIPT[i++ % LIVE_SCRIPT.length], at: new Date() }, ...e].slice(0, 20))
    const first = setTimeout(push, 2500)
    const id = setInterval(push, 20000)
    return () => { clearTimeout(first); clearInterval(id) }
  }, [])

  const setStatus = (id, status) => {
    setShortages(s => s.map(x => (x.id === id ? { ...x, status } : x)))
    setEvents(e => [{ type: status === 'resolved' ? 'approved' : 'shortage', en: `${id} ${status}`, ar: `${id} ${t('s_' + status)}`, at: new Date() }, ...e])
  }

  const pages = ['overview', 'map', 'shortages', 'forecast', 'audit']
  return (
    <div className="shell">
      <nav className="side">
        <div className="brand"><Drop /> {ar ? 'رعاية الثلاسيميا' : 'Thalassemia Care'}</div>
        {pages.map(p => (
          <button key={p} className={page === p ? 'nav on' : 'nav'} onClick={() => setPage(p)}>
            {t(p)}{p === 'shortages' && <span className="count">{shortages.filter(s => s.status !== 'resolved').length}</span>}
          </button>
        ))}
        <button className="lang" onClick={() => setLang(ar ? 'en' : 'ar')}>{ar ? 'English' : 'العربية'}</button>
      </nav>
      <main>
        <h1>{t(page)}</h1>
        {page === 'overview' && <Overview {...{ t, L, shortages, events, setPage }} />}
        {page === 'map' && <StockMap {...{ t, L }} />}
        {page === 'shortages' && <Shortages {...{ t, L, shortages, setStatus }} />}
        {page === 'forecast' && <Forecast t={t} />}
        {page === 'audit' && <Audit {...{ t, L }} />}
      </main>
    </div>
  )
}

const Drop = () => <svg width="18" height="22" viewBox="0 0 18 22" aria-hidden><path d="M9 1C9 1 1 10 1 14.5a8 8 0 0016 0C17 10 9 1 9 1z" fill="var(--crimson)" /></svg>
const total = b => b.stock.reduce((a, x) => a + (x ?? 0), 0)

function Overview({ t, L, shortages, events, setPage }) {
  const stale = BANKS.filter(b => b.sync > 24)
  return (
    <>
      <div className="kpis">
        <Kpi n={shortages.filter(s => s.status !== 'resolved').length} label={t('open')} tone="crimson" onClick={() => setPage('shortages')} />
        <Kpi n={2} label={t('pending')} />
        <Kpi n={stale.length} label={t('stale')} tone="amber" onClick={() => setPage('map')} />
        <Kpi n={BANKS.reduce((a, b) => a + total(b), 0)} label={t('total')} />
      </div>
      {stale.length > 0 && <p className="warn">⚠ {t('missing')} ({stale.map(b => L(b)).join('، ')})</p>}
      <div className="two">
        <section>
          <h2>{t('map')}</h2>
          <StockTable t={t} L={L} compact />
        </section>
        <section>
          <h2><span className="pulse" /> {t('live')}</h2>
          {events.length === 0 && <p className="mute">{t('none')}</p>}
          <ul className="feed">
            {events.map((e, i) => (
              <li key={e.at.getTime() + '' + i} className={'ev ' + e.type}>
                <span>{L(e)}</span><time>{e.at.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}</time>
              </li>
            ))}
          </ul>
        </section>
      </div>
    </>
  )
}

const Kpi = ({ n, label, tone, onClick }) => (
  <button className={'kpi ' + (tone || '')} onClick={onClick} disabled={!onClick}><b>{n}</b><span>{label}</span></button>
)

function StockTable({ t, L, compact }) {
  return (
    <table>
      <thead><tr><th>{t('bank')}</th>{GROUPS.map(g => <th key={g} className="num" dir="ltr">{g}</th>)}{!compact && <th className="num">{t('kneg')}</th>}<th>{t('updated')}</th></tr></thead>
      <tbody>
        {BANKS.map(b => (
          <tr key={b.id} className={b.sync > 24 ? 'stale' : ''}>
            <td>{L(b)}{b.paper && <small> · {t('paper')}</small>}</td>
            {b.stock.map((n, i) => <td key={i} className={'num ' + (n === null ? 'nd' : n <= 2 ? 'low' : '')}>{n ?? '—'}</td>)}
            {!compact && <td className="num">{b.kneg}</td>}
            <td className={b.sync > 24 ? 'amber' : 'mute'}>{t('hago', { h: b.sync })}</td>
          </tr>
        ))}
      </tbody>
    </table>
  )
}

function StockMap({ t, L }) {
  const [sel, setSel] = useState(BANKS[2])
  // Simple equirectangular projection of Egypt's populated band (lng 29.5-32.5, lat 26.5-31.6)
  const x = lng => ((lng - 29.5) / 3) * 420 + 30, y = lat => ((31.6 - lat) / 5.1) * 480 + 20
  return (
    <div className="two">
      <section>
        <svg viewBox="0 0 480 520" className="map" role="img" aria-label={t('map')}>
          <path d="M282 520 C270 420 262 330 268 250 C272 200 268 160 250 120 M250 120 C220 90 190 70 150 50 M250 120 C280 95 310 75 340 55" className="nile" />
          {BANKS.map(b => {
            const low = b.stock[0] <= 2, stale = b.sync > 24
            return (
              <g key={b.id} transform={`translate(${x(b.lng)},${y(b.lat)})`} onClick={() => setSel(b)} className="pin" tabIndex={0}
                onKeyDown={e => e.key === 'Enter' && setSel(b)}>
                <circle r={6 + total(b) / 8} className={low ? 'c-low' : 'c-ok'} strokeDasharray={stale ? '4 3' : ''} />
                <text y={-12 - total(b) / 8} textAnchor="middle">{L(b)}</text>
              </g>
            )
          })}
        </svg>
        <p className="mute small">● {t('total')} · ◌ {t('stale')}</p>
      </section>
      <section>
        <h2>{L(sel)}</h2>
        <p className={sel.sync > 24 ? 'amber' : 'mute'}>{t('updated')}: {t('hago', { h: sel.sync })}{sel.paper && ' · ' + t('paper')}</p>
        <div className="bars">
          {GROUPS.map((g, i) => (
            <div key={g} className="bar">
              <span dir="ltr">{g}</span>
              <div className="track"><div className={sel.stock[i] <= 2 ? 'fill low' : 'fill'} style={{ inlineSize: Math.min(100, (sel.stock[i] ?? 0) * 3) + '%' }} /></div>
              <b>{sel.stock[i] ?? <span className="amber">{t('nodata')}</span>}</b>
            </div>
          ))}
        </div>
        <p>{t('kneg')}: <b>{sel.kneg}</b></p>
        <h2 className="mt">{t('map')}</h2>
        <StockTable t={t} L={L} />
      </section>
    </div>
  )
}

function Shortages({ t, L, shortages, setStatus }) {
  return (
    <table>
      <thead><tr><th>ID</th><th>{t('bank')}</th><th>{t('need')}</th><th>{t('patient')}</th><th>{t('nearby')}</th><th>{t('status')}</th><th /></tr></thead>
      <tbody>
        {shortages.map(s => {
          const gi = GROUPS.indexOf(s.group)
          const near = BANKS.filter(b => b.id !== s.bank && (b.stock[gi] ?? 0) > 2)
          return (
            <tr key={s.id} className={s.status === 'resolved' ? 'done' : ''}>
              <td dir="ltr">{s.id}</td>
              <td>{L(BANKS.find(b => b.id === s.bank))}</td>
              <td dir="ltr" className="strong">{s.need}</td>
              <td>{L(s, 'patient')}</td>
              <td className="small">{near.map(b => `${L(b)} (${b.stock[gi]})`).join('، ') || '—'}</td>
              <td><span className={'tag ' + s.status}>{t('s_' + s.status)}</span></td>
              <td className="actions">
                {s.status === 'open' && <button onClick={() => setStatus(s.id, 'escalated')}>{t('escalate')}</button>}
                {s.status !== 'resolved' && <button className="ghost" onClick={() => setStatus(s.id, 'resolved')}>{t('resolve')}</button>}
              </td>
            </tr>
          )
        })}
      </tbody>
    </table>
  )
}

function Forecast({ t }) {
  const W = 640, H = 260, pad = 36, max = 75
  const px = i => pad + (i * (W - pad * 2)) / (FORECAST.length - 1), py = v => H - pad - (v / max) * (H - pad * 2)
  const band = FORECAST.map((f, i) => `${px(i)},${py(f[2])}`).join(' ') + ' ' + [...FORECAST].reverse().map((f, i) => `${px(FORECAST.length - 1 - i)},${py(f[1])}`).join(' ')
  const firstOver = FORECAST.findIndex(f => f[0] > STOCK_LINE) + 1
  return (
    <section>
      <h2>{t('fc_title')}</h2>
      <svg viewBox={`0 0 ${W} ${H}`} className="chart" dir="ltr" role="img" aria-label={t('fc_title')}>
        {[0, 25, 50, 75].map(v => <g key={v}><line x1={pad} x2={W - pad} y1={py(v)} y2={py(v)} className="grid" /><text x={pad - 8} y={py(v) + 4} textAnchor="end">{v}</text></g>)}
        <polygon points={band} className="band" />
        <polyline points={FORECAST.map((f, i) => `${px(i)},${py(f[0])}`).join(' ')} className="line" />
        {FORECAST.map((f, i) => <circle key={i} cx={px(i)} cy={py(f[0])} r="4" className={f[0] > STOCK_LINE ? 'dot over' : 'dot'} />)}
        <line x1={pad} x2={W - pad} y1={py(STOCK_LINE)} y2={py(STOCK_LINE)} className="supply" />
        {FORECAST.map((_, i) => <text key={i} x={px(i)} y={H - 12} textAnchor="middle">{t('wk')}{i + 1}</text>)}
      </svg>
      <p className="mute">{t('fc_note')}</p>
      {firstOver > 0 && <p className="callout">{t('drive', { w: firstOver })}</p>}
    </section>
  )
}

function Audit({ t, L }) {
  return (
    <table>
      <thead><tr><th>{t('time')}</th><th>{t('who')}</th><th>{t('action')}</th><th>{t('comment')}</th></tr></thead>
      <tbody>{AUDIT0.map((a, i) => <tr key={i}><td>{a.t}</td><td>{L(a, 'who')}</td><td>{L(a, 'what')}</td><td className="mute">{L(a, 'note') || '—'}</td></tr>)}</tbody>
    </table>
  )
}
