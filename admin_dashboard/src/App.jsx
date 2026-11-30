import { useEffect, useState } from 'react'

// ---- Mock backend (replace with fetch + socket.io-client later) ----
// Single-bank scope: in Egypt stock can't be shared between banks, so everything is one bank.
const BANK = { en: 'Abu El-Reesh Bank', ar: 'بنك أبو الريش', sync: 2 }
const GROUPS = ['O-', 'O+', 'A-', 'A+', 'B-', 'B+', 'AB-', 'AB+']
// units in stock, Kell-negative units, minimum safe level, units expiring within 7 days
const STOCK = [
  { g: 'O-', n: 2, kneg: 2, min: 6, exp: 1 }, { g: 'O+', n: 22, kneg: 18, min: 15, exp: 3 },
  { g: 'A-', n: 1, kneg: 1, min: 3, exp: 0 }, { g: 'A+', n: 14, kneg: 12, min: 10, exp: 2 },
  { g: 'B-', n: 2, kneg: 2, min: 3, exp: 0 }, { g: 'B+', n: 9, kneg: 8, min: 8, exp: 1 },
  { g: 'AB-', n: null, kneg: null, min: 1, exp: 0 }, { g: 'AB+', n: 4, kneg: 4, min: 3, exp: 0 },
]
const SHORTAGES0 = [
  { id: 'S-31', need: 'O− K− E−', patient: 'Omar Khaled', patientAr: 'عمر خالد', status: 'open', due: 1 },
  { id: 'S-30', need: 'O+ K−', patient: 'Mariam Adel', patientAr: 'مريم عادل', status: 'donors', due: 2 },
  { id: 'S-28', need: 'B− c+ e+', patient: 'Nour Sameh', patientAr: 'نور سامح', status: 'resolved', due: 0 },
]
const AUDIT0 = [
  { who: 'Dr. Hala Mostafa', whoAr: 'د. هالة مصطفى', what: 'approved U-7001 for P-1203', whatAr: 'وافقت على U-7001 للمريض P-1203', note: '', t: '09:42' },
  { who: 'Dr. Karim Fathy', whoAr: 'د. كريم فتحي', what: 'rejected U-6110 for P-1042', whatAr: 'رفض U-6110 للمريض P-1042', note: 'Kell positive, patient has anti-K', noteAr: 'الوحدة موجبة Kell والمريض لديه anti-K', t: '08:15' },
]
// Weekly demand forecast for this bank's patients (units): [predicted, low, high]
const FORECAST = [[41, 36, 47], [44, 38, 50], [43, 37, 50], [48, 41, 56], [52, 44, 61], [50, 42, 59], [55, 46, 65], [58, 48, 69]]
const SUPPLY = 46

const S = {
  overview: ['Overview', 'نظرة عامة'], shortages: ['Shortages', 'حالات النقص'],
  forecast: ['Demand forecast', 'توقع الطلب'], audit: ['Decisions log', 'سجل القرارات'],
  open: ['Open shortages', 'نقص مفتوح'], pending: ['Allocations waiting for a doctor', 'وحدات بانتظار الطبيب'],
  expiring: ['Units expiring in 7 days', 'وحدات تنتهي خلال ٧ أيام'], total: ['Units in stock', 'وحدات في المخزون'],
  stock: ['Stock by blood group', 'المخزون حسب الفصيلة'], group: ['Group', 'الفصيلة'], units: ['Units', 'الوحدات'],
  kneg: ['Kell-negative', 'سالب Kell'], min: ['Safe level', 'الحد الآمن'], exp7: ['Expiring ≤7d', 'تنتهي ≤٧ أيام'],
  below: ['below safe level', 'أقل من الحد الآمن'], nodata: ['not counted', 'غير محصى'],
  updated: ['Last update %h hours ago', 'آخر تحديث منذ %h ساعة'],
  live: ['Live updates', 'تحديثات مباشرة'], none: ['Nothing new yet.', 'لا جديد بعد.'],
  need: ['Needed', 'المطلوب'], patient: ['Patient', 'المريض'], status: ['Status', 'الحالة'], dueIn: ['Transfusion due', 'موعد النقل'],
  days: ['in %d days', 'بعد %d أيام'], tomorrow: ['tomorrow', 'غدًا'], s_open: ['Open', 'مفتوح'], s_donors: ['Donors called', 'تم استدعاء متبرعين'], s_resolved: ['Resolved', 'تم الحل'],
  call: ['Call matched donors', 'استدعاء متبرعين متوافقين'], resolve: ['Mark resolved', 'تحديد كمحلول'],
  sh_note: ['Stock can’t be borrowed from other banks, so shortages are solved by recalling donors with a matching phenotype.',
    'لا يمكن الاستعارة من بنوك أخرى، لذلك يُحل النقص باستدعاء متبرعين بنمط مستضدات متوافق.'],
  fc_title: ['Expected demand at this bank, next 8 weeks', 'الطلب المتوقع في هذا البنك، الأسابيع الثمانية القادمة'],
  fc_note: ['Shaded band: likely range. Dashed line: average weekly donations. Red weeks need a donor drive.',
    'المنطقة المظللة: النطاق المرجح. الخط المتقطع: متوسط التبرعات الأسبوعية. الأسابيع الحمراء تحتاج حملة تبرع.'],
  drive: ['Plan a donor drive before week %w', 'خطط لحملة تبرع قبل الأسبوع %w'], wk: ['W', 'أ'],
  who: ['Who', 'من'], action: ['Decision', 'القرار'], comment: ['Comment', 'التعليق'], time: ['Time', 'الوقت'],
  missing: ['Some groups weren’t counted in the last paper report. Numbers may be incomplete.', 'بعض الفصائل لم تُحصَ في آخر تقرير ورقي. قد تكون الأرقام ناقصة.'],
}

const LIVE_SCRIPT = [
  { type: 'shortage', en: 'Kell-negative O+ below 5 units', ar: 'وحدات O موجب سالبة Kell أقل من 5' },
  { type: 'approved', en: 'Dr. Hala approved U-5531 for Mariam Adel', ar: 'د. هالة وافقت على U-5531 لمريم عادل' },
  { type: 'inventory', en: '12 new units added from today’s donations', ar: 'أُضيفت 12 وحدة من تبرعات اليوم' },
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
    setEvents(e => [{ type: status === 'resolved' ? 'approved' : 'shortage', en: `${id}: ${S['s_' + status][0]}`, ar: `${id}: ${S['s_' + status][1]}`, at: new Date() }, ...e])
  }

  const pages = ['overview', 'shortages', 'forecast', 'audit']
  return (
    <div className="shell">
      <nav className="side">
        <div className="brand"><Drop /> <span>{ar ? 'رعاية الثلاسيميا' : 'Thalassemia Care'}<small>{L(BANK)}</small></span></div>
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
        {page === 'shortages' && <Shortages {...{ t, L, shortages, setStatus }} />}
        {page === 'forecast' && <Forecast t={t} />}
        {page === 'audit' && <Audit {...{ t, L }} />}
      </main>
    </div>
  )
}

const Drop = () => <svg width="18" height="22" viewBox="0 0 18 22" aria-hidden><path d="M9 1C9 1 1 10 1 14.5a8 8 0 0016 0C17 10 9 1 9 1z" fill="var(--crimson)" /></svg>

function Overview({ t, L, shortages, events, setPage }) {
  const total = STOCK.reduce((a, s) => a + (s.n ?? 0), 0)
  return (
    <>
      <div className="kpis">
        <Kpi n={shortages.filter(s => s.status !== 'resolved').length} label={t('open')} tone="crimson" onClick={() => setPage('shortages')} />
        <Kpi n={2} label={t('pending')} />
        <Kpi n={STOCK.reduce((a, s) => a + s.exp, 0)} label={t('expiring')} tone="amber" />
        <Kpi n={total} label={t('total')} />
      </div>
      {STOCK.some(s => s.n === null) && <p className="warn">⚠ {t('missing')}</p>}
      <div className="two">
        <section>
          <h2>{t('stock')}</h2>
          <p className="mute small">{t('updated', { h: BANK.sync })}</p>
          <StockTable t={t} />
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

function StockTable({ t }) {
  return (
    <table>
      <thead><tr><th>{t('group')}</th><th>{t('units')}</th><th className="num">{t('kneg')}</th><th className="num">{t('min')}</th><th className="num">{t('exp7')}</th></tr></thead>
      <tbody>
        {STOCK.map(s => {
          const low = s.n !== null && s.n < s.min
          return (
            <tr key={s.g}>
              <td dir="ltr" className="strong">{s.g}</td>
              <td>
                <div className="bar">
                  <div className="track"><div className={low ? 'fill low' : 'fill'} style={{ inlineSize: Math.min(100, ((s.n ?? 0) / 30) * 100) + '%' }} /></div>
                  <b className={low ? 'crimson' : ''}>{s.n ?? <span className="amber">{t('nodata')}</span>}</b>
                </div>
                {low && <small className="crimson">{t('below')}</small>}
              </td>
              <td className="num">{s.kneg ?? '—'}</td>
              <td className="num mute">{s.min}</td>
              <td className={'num ' + (s.exp ? 'amber' : 'mute')}>{s.exp}</td>
            </tr>
          )
        })}
      </tbody>
    </table>
  )
}

function Shortages({ t, L, shortages, setStatus }) {
  return (
    <>
      <p className="mute">{t('sh_note')}</p>
      <table>
        <thead><tr><th>ID</th><th>{t('need')}</th><th>{t('patient')}</th><th>{t('dueIn')}</th><th>{t('status')}</th><th /></tr></thead>
        <tbody>
          {shortages.map(s => (
            <tr key={s.id} className={s.status === 'resolved' ? 'done' : ''}>
              <td dir="ltr">{s.id}</td>
              <td dir="ltr" className="strong">{s.need}</td>
              <td>{L(s, 'patient')}</td>
              <td className={s.due <= 1 ? 'crimson' : ''}>{s.status === 'resolved' ? '—' : (s.due === 1 ? t('tomorrow') : t('days', { d: s.due }))}</td>
              <td><span className={'tag ' + s.status}>{t('s_' + s.status)}</span></td>
              <td className="actions">
                {s.status === 'open' && <button onClick={() => setStatus(s.id, 'donors')}>{t('call')}</button>}
                {s.status !== 'resolved' && <button className="ghost" onClick={() => setStatus(s.id, 'resolved')}>{t('resolve')}</button>}
              </td>
            </tr>
          ))}
        </tbody>
      </table>
    </>
  )
}

function Forecast({ t }) {
  const W = 640, H = 260, pad = 36, max = 75
  const px = i => pad + (i * (W - pad * 2)) / (FORECAST.length - 1), py = v => H - pad - (v / max) * (H - pad * 2)
  const band = FORECAST.map((f, i) => `${px(i)},${py(f[2])}`).join(' ') + ' ' + [...FORECAST].reverse().map((f, i) => `${px(FORECAST.length - 1 - i)},${py(f[1])}`).join(' ')
  const firstOver = FORECAST.findIndex(f => f[0] > SUPPLY) + 1
  return (
    <section>
      <h2>{t('fc_title')}</h2>
      <svg viewBox={`0 0 ${W} ${H}`} className="chart" dir="ltr" role="img" aria-label={t('fc_title')}>
        {[0, 25, 50, 75].map(v => <g key={v}><line x1={pad} x2={W - pad} y1={py(v)} y2={py(v)} className="grid" /><text x={pad - 8} y={py(v) + 4} textAnchor="end">{v}</text></g>)}
        <polygon points={band} className="band" />
        <polyline points={FORECAST.map((f, i) => `${px(i)},${py(f[0])}`).join(' ')} className="line" />
        {FORECAST.map((f, i) => <circle key={i} cx={px(i)} cy={py(f[0])} r="4" className={f[0] > SUPPLY ? 'dot over' : 'dot'} />)}
        <line x1={pad} x2={W - pad} y1={py(SUPPLY)} y2={py(SUPPLY)} className="supply" />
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
