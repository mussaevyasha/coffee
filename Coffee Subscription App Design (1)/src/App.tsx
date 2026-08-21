import { useState, useEffect, useRef } from 'react'

// ─── Types ───────────────────────────────────────────────────────────────────

type Screen = 'splash' | 'onboarding' | 'auth' | 'register' | 'otp' | 'main'
type Tab = 'map' | 'qr' | 'counter' | 'profile'
type MapView = 'map' | 'list'

interface Cafe {
  id: number
  name: string
  address: string
  distance: string
  rating: number
  reviews: number
  isOpen: boolean
  hours: string
  img: string
  tags: string[]
}

// ─── Data ────────────────────────────────────────────────────────────────────

const CAFES: Cafe[] = [
  { id: 1, name: 'Ritual Coffee', address: 'ул. Абая 14, Алматы', distance: '0.3 км', rating: 4.9, reviews: 312, isOpen: true, hours: '07:00–22:00', img: 'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?w=400&h=260&fit=crop&auto=format', tags: ['Specialty', 'WiFi'] },
  { id: 2, name: 'Black Bear', address: 'пр. Достык 5, Алматы', distance: '0.7 км', rating: 4.7, reviews: 198, isOpen: true, hours: '08:00–21:00', img: 'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?w=400&h=260&fit=crop&auto=format', tags: ['Тихо', 'Specialty'] },
  { id: 3, name: 'Nomad Brew', address: 'ул. Панфилова 22, Алматы', distance: '1.1 км', rating: 4.6, reviews: 87, isOpen: false, hours: '09:00–20:00', img: 'https://images.unsplash.com/photo-1509042239860-f550ce710b93?w=400&h=260&fit=crop&auto=format', tags: ['Кофе', 'Снеки'] },
  { id: 4, name: 'Steppe House', address: 'ул. Сейфуллина 89, Алматы', distance: '1.6 км', rating: 4.5, reviews: 54, isOpen: true, hours: '07:30–22:30', img: 'https://images.unsplash.com/photo-1442512595331-e89e73853f31?w=400&h=260&fit=crop&auto=format', tags: ['WiFi', 'Уютно'] },
  { id: 5, name: 'Auyl Coffee', address: 'пр. Назарбаева 101', distance: '2.0 км', rating: 4.4, reviews: 142, isOpen: true, hours: '08:00–22:00', img: 'https://images.unsplash.com/photo-1554118811-1e0d58224f24?w=400&h=260&fit=crop&auto=format', tags: ['Specialty', 'Тихо'] },
]

const CITIES = ['Алматы', 'Астана', 'Шымкент', 'Атырау', 'Актобе', 'Тараз', 'Семей', 'Павлодар', 'Костанай', 'Усть-Каменогорск']

const PLANS = [
  { id: 'base', name: 'Base', coffees: 22, price: 14900, color: '#d47c3a' },
  { id: 'plus', name: 'Plus', coffees: 23, price: 18900, color: '#7a9e7e', badge: 'Популярный' },
  { id: 'max', name: 'Max', coffees: 23, price: 24900, color: '#c4756a', badge: 'VIP' },
]

// ─── Helpers ─────────────────────────────────────────────────────────────────

function generateQR(): string {
  return Math.random().toString(36).slice(2, 10).toUpperCase()
}

// ─── Sub-components ──────────────────────────────────────────────────────────

function StarRating({ rating }: { rating: number }) {
  return (
    <span className="flex items-center gap-0.5">
      {[1,2,3,4,5].map(i => (
        <svg key={i} width="10" height="10" viewBox="0 0 10 10" fill={i <= Math.round(rating) ? '#d47c3a' : '#3d2415'}>
          <path d="M5 1l1.12 2.26L8.5 3.63l-1.75 1.7.41 2.42L5 6.5 2.84 7.75l.41-2.42L1.5 3.63l2.38-.37z"/>
        </svg>
      ))}
    </span>
  )
}

// ─── Splash / Onboarding ─────────────────────────────────────────────────────

const ONBOARDING_SLIDES = [
  {
    title: 'Кофе каждый день',
    body: 'До 23 чашек в месяц в лучших кофейнях города — по одной подписке.',
    icon: '☕',
  },
  {
    title: 'Просто покажи QR',
    body: 'Бариста сканирует ваш код — и кофе уже готовится. Без наличных.',
    icon: '📱',
  },
  {
    title: 'Кофейни рядом',
    body: 'Карта ближайших партнёрских кофеен с режимом работы и отзывами.',
    icon: '📍',
  },
]

function SplashScreen({ onDone }: { onDone: () => void }) {
  const [phase, setPhase] = useState<'cup' | 'logo'>(  'cup')

  useEffect(() => {
    const t1 = setTimeout(() => setPhase('logo'), 1800)
    const t2 = setTimeout(() => onDone(), 3400)
    return () => { clearTimeout(t1); clearTimeout(t2) }
  }, [onDone])

  return (
    <div className="h-full flex flex-col items-center justify-center" style={{ background: '#1a0f0a' }}>
      {/* Coffee cup illustration */}
      <div className="relative flex flex-col items-center" style={{ animation: 'fadeIn 0.5s ease both' }}>
        {/* Steam */}
        <div className="flex gap-3 mb-1" style={{ height: 48 }}>
          <div className="steam-1" style={{ width: 4, borderRadius: 4, background: 'linear-gradient(to top, #d47c3a88, transparent)', height: 40 }}/>
          <div className="steam-3" style={{ width: 4, borderRadius: 4, background: 'linear-gradient(to top, #d47c3a88, transparent)', height: 48 }}/>
          <div className="steam-2" style={{ width: 4, borderRadius: 4, background: 'linear-gradient(to top, #d47c3a88, transparent)', height: 40 }}/>
        </div>
        {/* Cup */}
        <svg width="120" height="100" viewBox="0 0 120 100" fill="none">
          {/* Saucer */}
          <ellipse cx="60" cy="88" rx="46" ry="8" fill="#3d2415"/>
          {/* Cup body */}
          <path d="M28 40 L38 82 H82 L92 40 Z" fill="#2d1a11" stroke="#d47c3a" strokeWidth="1.5" strokeLinejoin="round"/>
          {/* Cup rim */}
          <ellipse cx="60" cy="40" rx="32" ry="6" fill="#3d2415" stroke="#d47c3a" strokeWidth="1.5"/>
          {/* Coffee surface */}
          <ellipse cx="60" cy="40" rx="26" ry="4.5" fill="#5c3318"/>
          {/* Handle */}
          <path d="M92 50 Q110 50 110 62 Q110 74 92 74" fill="none" stroke="#d47c3a" strokeWidth="2.5" strokeLinecap="round"/>
          {/* Latte art */}
          <ellipse cx="60" cy="40" rx="14" ry="2.5" fill="#7a4520" opacity="0.5"/>
          <path d="M54 39 Q60 36 66 39" fill="none" stroke="#d47c3a" strokeWidth="1" opacity="0.4"/>
        </svg>

        {/* Ripple rings */}
        <div className="absolute" style={{ bottom: 8, width: 80, height: 16, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
          {[0, 0.4, 0.8].map((delay, i) => (
            <div key={i} className="absolute rounded-full border" style={{ width: 60 + i*20, height: 12 + i*4, borderColor: '#d47c3a', opacity: 0, animation: `ripple 2s ease-out ${delay}s infinite` }}/>
          ))}
        </div>
      </div>

      {phase === 'logo' && (
        <div className="mt-10 text-center" style={{ animation: 'fadeUp 0.7s ease both' }}>
          <p style={{ fontFamily: 'Fraunces, serif', fontSize: 36, color: '#f5edd8', letterSpacing: '-0.5px', fontWeight: 600 }}>
            brew<span style={{ color: '#d47c3a' }}>club</span>
          </p>
          <p style={{ fontFamily: 'Outfit, sans-serif', fontSize: 13, color: '#a08060', marginTop: 4, letterSpacing: 2 }}>
            COFFEE SUBSCRIPTION
          </p>
        </div>
      )}
    </div>
  )
}

function OnboardingScreen({ onDone }: { onDone: () => void }) {
  const [slide, setSlide] = useState(0)

  const next = () => {
    if (slide < ONBOARDING_SLIDES.length - 1) setSlide(s => s + 1)
    else onDone()
  }

  const s = ONBOARDING_SLIDES[slide]

  return (
    <div className="h-full flex flex-col" style={{ background: '#1a0f0a' }}>
      {/* Skip */}
      <div className="flex justify-end px-6 pt-14">
        <button onClick={onDone} style={{ color: '#a08060', fontFamily: 'Outfit', fontSize: 14 }}>
          Пропустить
        </button>
      </div>

      {/* Illustration */}
      <div className="flex-1 flex flex-col items-center justify-center px-8">
        <div key={slide} style={{ animation: 'onboard-slide-in 0.45s cubic-bezier(0.34,1.56,0.64,1) both' }}>
          <div className="flex items-center justify-center mb-8" style={{
            width: 140, height: 140, borderRadius: 40,
            background: 'linear-gradient(135deg, #2d1a11 0%, #3d2415 100%)',
            border: '1.5px solid #5c3318',
            margin: '0 auto',
            boxShadow: '0 20px 60px #00000080'
          }}>
            <span style={{ fontSize: 64 }}>{s.icon}</span>
          </div>
          <h2 style={{ fontFamily: 'Fraunces, serif', fontSize: 30, color: '#f5edd8', textAlign: 'center', fontWeight: 600, marginBottom: 12, lineHeight: 1.2 }}>
            {s.title}
          </h2>
          <p style={{ fontFamily: 'Outfit, sans-serif', fontSize: 15, color: '#a08060', textAlign: 'center', lineHeight: 1.6, maxWidth: 280, margin: '0 auto' }}>
            {s.body}
          </p>
        </div>
      </div>

      {/* Dots + Button */}
      <div className="px-6 pb-14 flex flex-col items-center gap-6">
        <div className="flex gap-2">
          {ONBOARDING_SLIDES.map((_, i) => (
            <div key={i} style={{
              width: i === slide ? 24 : 6, height: 6, borderRadius: 3,
              background: i === slide ? '#d47c3a' : '#3d2415',
              transition: 'all 0.3s ease'
            }}/>
          ))}
        </div>
        <button onClick={next} style={{
          width: '100%', padding: '16px', borderRadius: 16,
          background: 'linear-gradient(135deg, #d47c3a, #e8954d)',
          color: '#1a0f0a', fontFamily: 'Outfit', fontSize: 16, fontWeight: 600,
          border: 'none', cursor: 'pointer',
          boxShadow: '0 8px 24px #d47c3a44'
        }}>
          {slide < ONBOARDING_SLIDES.length - 1 ? 'Далее' : 'Начать'}
        </button>
      </div>
    </div>
  )
}

// ─── Auth ─────────────────────────────────────────────────────────────────────

function AuthScreen({ onLogin, onRegister }: { onLogin: () => void; onRegister: () => void }) {
  return (
    <div className="h-full flex flex-col" style={{ background: '#1a0f0a' }}>
      {/* Hero */}
      <div className="relative overflow-hidden" style={{ height: '45%' }}>
        <img
          src="https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?w=600&h=400&fit=crop&auto=format"
          alt="Кофе"
          className="w-full h-full object-cover"
        />
        <div style={{ position: 'absolute', inset: 0, background: 'linear-gradient(to bottom, #1a0f0a44 0%, #1a0f0a 100%)' }}/>
        <div className="absolute bottom-0 left-0 px-6 pb-6" style={{ animation: 'fadeUp 0.7s 0.2s ease both', opacity: 0 }}>
          <p style={{ fontFamily: 'Fraunces, serif', fontSize: 32, color: '#f5edd8', fontWeight: 600, lineHeight: 1.15 }}>
            Добро<br/>пожаловать
          </p>
          <p style={{ fontFamily: 'Outfit', fontSize: 14, color: '#a08060', marginTop: 4 }}>
            Кофе по подписке в Казахстане
          </p>
        </div>
      </div>

      <div className="flex-1 flex flex-col justify-end px-6 pb-14 gap-4" style={{ animation: 'slideUp 0.6s 0.4s ease both', opacity: 0 }}>
        <button onClick={onRegister} style={{
          width: '100%', padding: '16px', borderRadius: 16,
          background: 'linear-gradient(135deg, #d47c3a, #e8954d)',
          color: '#1a0f0a', fontFamily: 'Outfit', fontSize: 16, fontWeight: 600,
          border: 'none', cursor: 'pointer',
          boxShadow: '0 8px 24px #d47c3a44'
        }}>
          Зарегистрироваться
        </button>
        <button onClick={onLogin} style={{
          width: '100%', padding: '16px', borderRadius: 16,
          background: '#2d1a11',
          color: '#f5edd8', fontFamily: 'Outfit', fontSize: 16, fontWeight: 600,
          border: '1.5px solid #5c3318', cursor: 'pointer'
        }}>
          Войти
        </button>
        <p style={{ textAlign: 'center', fontFamily: 'Outfit', fontSize: 12, color: '#5c3318', marginTop: 4 }}>
          Нажимая, вы соглашаетесь с условиями использования
        </p>
      </div>
    </div>
  )
}

function RegisterScreen({ onSuccess }: { onSuccess: () => void }) {
  const [step, setStep] = useState<'form' | 'otp'>('form')
  const [phone, setPhone] = useState('+7 ')
  const [name, setName] = useState('')
  const [gender, setGender] = useState<'male' | 'female' | ''>('')
  const [city, setCity] = useState('')
  const [showCities, setShowCities] = useState(false)
  const [otp, setOtp] = useState(['', '', '', ''])
  const [loading, setLoading] = useState(false)
  const otpRefs = useRef<(HTMLInputElement | null)[]>([])

  const handleSend = () => {
    if (!phone || !name || !gender || !city) return
    setLoading(true)
    setTimeout(() => { setLoading(false); setStep('otp') }, 1200)
  }

  const handleOtpInput = (i: number, val: string) => {
    const next = [...otp]
    next[i] = val.slice(-1)
    setOtp(next)
    if (val && i < 3) otpRefs.current[i+1]?.focus()
    if (next.every(v => v !== '')) {
      setTimeout(() => onSuccess(), 600)
    }
  }

  const inputStyle = {
    width: '100%', padding: '14px 16px', borderRadius: 14,
    background: '#2d1a11', border: '1.5px solid #5c3318',
    color: '#f5edd8', fontFamily: 'Outfit', fontSize: 15, outline: 'none',
  }

  const labelStyle = { fontFamily: 'Outfit', fontSize: 12, color: '#a08060', marginBottom: 6, display: 'block', letterSpacing: 0.5 }

  if (step === 'otp') return (
    <div className="h-full flex flex-col" style={{ background: '#1a0f0a' }}>
      <div className="px-6 pt-14">
        <button onClick={() => setStep('form')} style={{ color: '#a08060', fontFamily: 'Outfit', fontSize: 14, background: 'none', border: 'none', cursor: 'pointer', padding: 0 }}>
          ← Назад
        </button>
      </div>
      <div className="flex-1 flex flex-col justify-center px-6" style={{ animation: 'fadeUp 0.5s ease both' }}>
        <div className="mb-2" style={{ width: 64, height: 64, borderRadius: 20, background: '#2d1a11', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
          <span style={{ fontSize: 28 }}>💬</span>
        </div>
        <h2 style={{ fontFamily: 'Fraunces, serif', fontSize: 28, color: '#f5edd8', fontWeight: 600, marginTop: 16, marginBottom: 8 }}>Код из WhatsApp</h2>
        <p style={{ fontFamily: 'Outfit', fontSize: 14, color: '#a08060', marginBottom: 40 }}>
          Отправили 4-значный код на {phone}
        </p>
        <div className="flex gap-3 justify-center mb-10">
          {otp.map((v, i) => (
            <input
              key={i}
              ref={el => { otpRefs.current[i] = el }}
              value={v}
              onChange={e => handleOtpInput(i, e.target.value)}
              maxLength={1}
              type="tel"
              style={{
                width: 62, height: 70, borderRadius: 16, textAlign: 'center',
                background: '#2d1a11', border: `2px solid ${v ? '#d47c3a' : '#5c3318'}`,
                color: '#f5edd8', fontFamily: 'Outfit', fontSize: 28, fontWeight: 700, outline: 'none'
              }}
            />
          ))}
        </div>
        <button onClick={onSuccess} style={{
          width: '100%', padding: '16px', borderRadius: 16,
          background: 'linear-gradient(135deg, #d47c3a, #e8954d)',
          color: '#1a0f0a', fontFamily: 'Outfit', fontSize: 16, fontWeight: 600,
          border: 'none', cursor: 'pointer'
        }}>
          Подтвердить
        </button>
        <p style={{ textAlign: 'center', fontFamily: 'Outfit', fontSize: 13, color: '#5c3318', marginTop: 16, cursor: 'pointer' }}>
          Отправить повторно через 45 сек
        </p>
      </div>
    </div>
  )

  return (
    <div className="h-full flex flex-col overflow-y-auto" style={{ background: '#1a0f0a' }}>
      <div className="px-6 pt-14">
        <h2 style={{ fontFamily: 'Fraunces, serif', fontSize: 28, color: '#f5edd8', fontWeight: 600, marginBottom: 4 }}>Регистрация</h2>
        <p style={{ fontFamily: 'Outfit', fontSize: 14, color: '#a08060', marginBottom: 32 }}>Создайте аккаунт и выберите подписку</p>
      </div>

      <div className="px-6 pb-10 flex flex-col gap-5">
        <div>
          <label style={labelStyle}>Номер телефона</label>
          <input value={phone} onChange={e => setPhone(e.target.value)} placeholder="+7 777 000 00 00" type="tel" style={inputStyle}/>
        </div>
        <div>
          <label style={labelStyle}>Имя</label>
          <input value={name} onChange={e => setName(e.target.value)} placeholder="Ваше имя" style={inputStyle}/>
        </div>
        <div>
          <label style={labelStyle}>Пол</label>
          <div className="flex gap-3">
            {(['male', 'female'] as const).map(g => (
              <button key={g} onClick={() => setGender(g)} style={{
                flex: 1, padding: '12px', borderRadius: 12,
                background: gender === g ? '#d47c3a' : '#2d1a11',
                border: `1.5px solid ${gender === g ? '#d47c3a' : '#5c3318'}`,
                color: gender === g ? '#1a0f0a' : '#f5edd8',
                fontFamily: 'Outfit', fontSize: 14, fontWeight: gender === g ? 600 : 400, cursor: 'pointer'
              }}>
                {g === 'male' ? '👨 Мужской' : '👩 Женский'}
              </button>
            ))}
          </div>
        </div>

        <div>
          <label style={labelStyle}>Город</label>
          <div className="relative">
            <button onClick={() => setShowCities(!showCities)} style={{
              ...inputStyle, textAlign: 'left', cursor: 'pointer',
              color: city ? '#f5edd8' : '#5c3318',
              display: 'flex', alignItems: 'center', justifyContent: 'space-between'
            }}>
              <span>{city || 'Выберите город'}</span>
              <span style={{ color: '#a08060' }}>▾</span>
            </button>
            {showCities && (
              <div style={{
                position: 'absolute', top: 'calc(100% + 8px)', left: 0, right: 0,
                background: '#2d1a11', border: '1.5px solid #5c3318', borderRadius: 14,
                zIndex: 20, maxHeight: 200, overflowY: 'auto'
              }}>
                <button onClick={() => { setCity('📍 По местоположению'); setShowCities(false) }} style={{
                  width: '100%', padding: '12px 16px', textAlign: 'left',
                  background: 'none', border: 'none', borderBottom: '1px solid #3d2415',
                  color: '#d47c3a', fontFamily: 'Outfit', fontSize: 14, cursor: 'pointer'
                }}>
                  📍 Определить автоматически
                </button>
                {CITIES.map(c => (
                  <button key={c} onClick={() => { setCity(c); setShowCities(false) }} style={{
                    width: '100%', padding: '12px 16px', textAlign: 'left',
                    background: 'none', border: 'none', borderBottom: '1px solid #3d241533',
                    color: '#f5edd8', fontFamily: 'Outfit', fontSize: 14, cursor: 'pointer'
                  }}>
                    {c}
                  </button>
                ))}
              </div>
            )}
          </div>
        </div>

        <button onClick={handleSend} disabled={loading || !phone || !name || !gender || !city} style={{
          width: '100%', padding: '16px', borderRadius: 16, marginTop: 8,
          background: (!phone || !name || !gender || !city) ? '#3d2415' : 'linear-gradient(135deg, #d47c3a, #e8954d)',
          color: (!phone || !name || !gender || !city) ? '#5c3318' : '#1a0f0a',
          fontFamily: 'Outfit', fontSize: 16, fontWeight: 600,
          border: 'none', cursor: 'pointer', transition: 'all 0.2s'
        }}>
          {loading ? 'Отправка кода…' : 'Получить код в WhatsApp'}
        </button>
      </div>
    </div>
  )
}

// ─── Map Tab ──────────────────────────────────────────────────────────────────

function MapTab() {
  const [view, setView] = useState<MapView>('list')
  const [filter, setFilter] = useState<'all' | 'open' | 'top'>('all')

  const filtered = CAFES.filter(c => {
    if (filter === 'open') return c.isOpen
    if (filter === 'top') return c.rating >= 4.7
    return true
  })

  return (
    <div className="h-full flex flex-col overflow-hidden">
      {/* Header */}
      <div className="px-5 pt-14 pb-4" style={{ background: '#1a0f0a' }}>
        <div className="flex items-center justify-between mb-4">
          <div>
            <p style={{ fontFamily: 'Outfit', fontSize: 12, color: '#a08060', letterSpacing: 0.5 }}>КОФЕЙНИ РЯДОМ</p>
            <h1 style={{ fontFamily: 'Fraunces, serif', fontSize: 24, color: '#f5edd8', fontWeight: 600 }}>Алматы</h1>
          </div>
          {/* View toggle */}
          <div className="flex" style={{ background: '#2d1a11', borderRadius: 12, padding: 3, gap: 2 }}>
            {(['list', 'map'] as MapView[]).map(v => (
              <button key={v} onClick={() => setView(v)} style={{
                padding: '7px 14px', borderRadius: 9,
                background: view === v ? '#d47c3a' : 'none',
                color: view === v ? '#1a0f0a' : '#a08060',
                fontFamily: 'Outfit', fontSize: 13, fontWeight: 600, border: 'none', cursor: 'pointer'
              }}>
                {v === 'list' ? '☰' : '🗺'}
              </button>
            ))}
          </div>
        </div>

        {/* Filters */}
        <div className="flex gap-2">
          {[['all', 'Все'], ['open', 'Открыто'], ['top', 'Топ ★4.7+']] .map(([k, label]) => (
            <button key={k} onClick={() => setFilter(k as typeof filter)} style={{
              padding: '7px 14px', borderRadius: 20,
              background: filter === k ? '#d47c3a' : '#2d1a11',
              color: filter === k ? '#1a0f0a' : '#a08060',
              fontFamily: 'Outfit', fontSize: 13, fontWeight: filter === k ? 600 : 400,
              border: `1.5px solid ${filter === k ? '#d47c3a' : '#3d2415'}`,
              cursor: 'pointer', whiteSpace: 'nowrap'
            }}>
              {label}
            </button>
          ))}
        </div>
      </div>

      {view === 'map' ? (
        /* Fake map */
        <div className="flex-1 relative" style={{ background: '#1e1208' }}>
          <div style={{ position: 'absolute', inset: 0, backgroundImage: 'linear-gradient(#3d241520 1px, transparent 1px), linear-gradient(90deg, #3d241520 1px, transparent 1px)', backgroundSize: '40px 40px' }}/>
          {/* "Streets" */}
          <svg width="100%" height="100%" style={{ position: 'absolute', inset: 0 }}>
            <line x1="0" y1="40%" x2="100%" y2="40%" stroke="#3d2415" strokeWidth="8"/>
            <line x1="0" y1="65%" x2="100%" y2="65%" stroke="#3d2415" strokeWidth="5"/>
            <line x1="35%" y1="0" x2="35%" y2="100%" stroke="#3d2415" strokeWidth="8"/>
            <line x1="65%" y1="0" x2="65%" y2="100%" stroke="#3d2415" strokeWidth="5"/>
            <line x1="0" y1="20%" x2="100%" y2="20%" stroke="#3d2415" strokeWidth="3" strokeDasharray="6 4"/>
          </svg>
          {/* Pins */}
          {CAFES.map((c, i) => {
            const positions = [
              { x: '35%', y: '40%' }, { x: '65%', y: '38%' },
              { x: '42%', y: '65%' }, { x: '70%', y: '62%' },
              { x: '28%', y: '55%' }
            ]
            const p = positions[i]
            return (
              <div key={c.id} style={{ position: 'absolute', left: p.x, top: p.y, transform: 'translate(-50%, -100%)' }}>
                <div style={{
                  background: c.isOpen ? '#d47c3a' : '#5c3318', color: '#1a0f0a',
                  padding: '4px 8px', borderRadius: 8, fontFamily: 'Outfit', fontSize: 11, fontWeight: 700,
                  whiteSpace: 'nowrap', boxShadow: '0 4px 12px #00000060'
                }}>
                  ☕ {c.name.split(' ')[0]}
                </div>
                <div style={{ width: 2, height: 8, background: c.isOpen ? '#d47c3a' : '#5c3318', margin: '0 auto' }}/>
              </div>
            )
          })}
          {/* User pin */}
          <div style={{ position: 'absolute', left: '50%', top: '50%', transform: 'translate(-50%, -50%)' }}>
            <div style={{ width: 16, height: 16, borderRadius: '50%', background: '#d47c3a', border: '3px solid #f5edd8', boxShadow: '0 0 0 4px #d47c3a44' }}/>
          </div>
        </div>
      ) : (
        <div className="flex-1 overflow-y-auto px-5 pb-4 flex flex-col gap-3">
          {filtered.map(cafe => (
            <div key={cafe.id} style={{
              background: '#2d1a11', borderRadius: 20, overflow: 'hidden',
              border: '1.5px solid #3d2415',
              animation: 'fadeUp 0.4s ease both'
            }}>
              <div className="relative" style={{ height: 130 }}>
                <img src={cafe.img} alt={cafe.name} className="w-full h-full object-cover"/>
                <div style={{ position: 'absolute', inset: 0, background: 'linear-gradient(to top, #2d1a11cc, transparent)' }}/>
                <div style={{
                  position: 'absolute', top: 10, right: 10,
                  background: cafe.isOpen ? '#7a9e7e' : '#c4756a',
                  color: '#fff', padding: '3px 10px', borderRadius: 20,
                  fontFamily: 'Outfit', fontSize: 11, fontWeight: 600
                }}>
                  {cafe.isOpen ? 'Открыто' : 'Закрыто'}
                </div>
              </div>
              <div className="p-4">
                <div className="flex items-start justify-between">
                  <div>
                    <p style={{ fontFamily: 'Fraunces, serif', fontSize: 18, color: '#f5edd8', fontWeight: 600 }}>{cafe.name}</p>
                    <p style={{ fontFamily: 'Outfit', fontSize: 12, color: '#a08060', marginTop: 2 }}>{cafe.address}</p>
                  </div>
                  <p style={{ fontFamily: 'Outfit', fontSize: 12, color: '#d47c3a', fontWeight: 600, whiteSpace: 'nowrap' }}>{cafe.distance}</p>
                </div>
                <div className="flex items-center gap-3 mt-3">
                  <StarRating rating={cafe.rating}/>
                  <span style={{ fontFamily: 'Outfit', fontSize: 12, color: '#d47c3a', fontWeight: 600 }}>{cafe.rating}</span>
                  <span style={{ fontFamily: 'Outfit', fontSize: 12, color: '#5c3318' }}>{cafe.reviews} отзывов</span>
                  <span style={{ fontFamily: 'Outfit', fontSize: 12, color: '#5c3318', marginLeft: 'auto' }}>⏰ {cafe.hours}</span>
                </div>
                <div className="flex gap-2 mt-3">
                  {cafe.tags.map(t => (
                    <span key={t} style={{ padding: '3px 10px', borderRadius: 20, background: '#3d2415', color: '#a08060', fontFamily: 'Outfit', fontSize: 11 }}>
                      {t}
                    </span>
                  ))}
                </div>
              </div>
            </div>
          ))}
        </div>
      )}
    </div>
  )
}

// ─── QR Tab ───────────────────────────────────────────────────────────────────

function QRTab() {
  const [code, setCode] = useState(generateQR())
  const [refreshing, setRefreshing] = useState(false)
  const [timeLeft, setTimeLeft] = useState(30)

  useEffect(() => {
    const interval = setInterval(() => {
      setTimeLeft(t => {
        if (t <= 1) {
          setRefreshing(true)
          setTimeout(() => {
            setCode(generateQR())
            setRefreshing(false)
          }, 400)
          return 30
        }
        return t - 1
      })
    }, 1000)
    return () => clearInterval(interval)
  }, [])

  const circumference = 2 * Math.PI * 52
  const dashOffset = circumference * (1 - timeLeft / 30)

  return (
    <div className="h-full flex flex-col items-center" style={{ background: '#1a0f0a' }}>
      <div className="pt-14 pb-6 px-5 w-full">
        <p style={{ fontFamily: 'Outfit', fontSize: 12, color: '#a08060', letterSpacing: 0.5 }}>МОЙ QR-КОД</p>
        <h1 style={{ fontFamily: 'Fraunces, serif', fontSize: 24, color: '#f5edd8', fontWeight: 600 }}>Покажи бариста</h1>
      </div>

      <div className="flex-1 flex flex-col items-center justify-center w-full px-6">
        {/* QR Card */}
        <div style={{
          width: '100%', maxWidth: 320,
          background: '#f5edd8', borderRadius: 28,
          padding: 24,
          boxShadow: '0 32px 80px #d47c3a22, 0 8px 32px #00000080',
          position: 'relative',
          opacity: refreshing ? 0.4 : 1,
          transition: 'opacity 0.3s'
        }}>
          {/* Logo stripe */}
          <div className="flex items-center justify-between mb-5">
            <p style={{ fontFamily: 'Fraunces, serif', fontSize: 22, color: '#1a0f0a', fontWeight: 700 }}>
              brew<span style={{ color: '#d47c3a' }}>club</span>
            </p>
            <span style={{ fontFamily: 'Outfit', fontSize: 11, color: '#a08060', fontWeight: 600 }}>РАЗОВЫЙ КОД</span>
          </div>

          {/* QR Code visual */}
          <div style={{ position: 'relative' }}>
            <svg width="100%" viewBox="0 0 240 240" style={{ display: 'block' }}>
              {/* Background */}
              <rect width="240" height="240" rx="12" fill="#1a0f0a"/>
              {/* Corner squares */}
              {[[16,16],[172,16],[16,172]].map(([x,y], i) => (
                <g key={i}>
                  <rect x={x} y={y} width={52} height={52} rx="6" fill="#d47c3a"/>
                  <rect x={x+6} y={y+6} width={40} height={40} rx="4" fill="#1a0f0a"/>
                  <rect x={x+13} y={y+13} width={26} height={26} rx="3" fill="#d47c3a"/>
                </g>
              ))}
              {/* Data modules (deterministic grid based on code) */}
              {Array.from({ length: 100 }).map((_, idx) => {
                const row = Math.floor(idx / 10)
                const col = idx % 10
                const hash = (code.charCodeAt(idx % code.length) + idx * 7) % 3
                if (hash === 0) return null
                const x = 80 + col * 8.5
                const y = 80 + row * 8.5
                if (x > 220 || y > 220) return null
                return <rect key={idx} x={x} y={y} width={6} height={6} rx="1" fill={hash === 1 ? '#f5edd8' : '#d47c3a'}/>
              })}
              {/* Center logo */}
              <rect x="104" y="104" width="32" height="32" rx="6" fill="#1a0f0a"/>
              <text x="120" y="126" textAnchor="middle" fontSize="18" fill="#d47c3a">☕</text>
              {/* Scan line */}
              <line x1="16" y1="0" x2="224" y2="0" stroke="#d47c3a" strokeWidth="2" opacity="0.8" className="qr-scan-line" style={{ position: 'relative' }}/>
            </svg>

            {/* Scan animation line */}
            <div style={{
              position: 'absolute', left: 16, right: 16, height: 2,
              background: 'linear-gradient(90deg, transparent, #d47c3a, transparent)',
              boxShadow: '0 0 8px #d47c3a',
              animation: 'qr-scan 2.2s ease-in-out infinite'
            }}/>
          </div>

          {/* Code text */}
          <div className="mt-4 text-center">
            <p style={{ fontFamily: 'JetBrains Mono, monospace', fontSize: 20, color: '#1a0f0a', fontWeight: 700, letterSpacing: 6 }}>
              {code}
            </p>
            <p style={{ fontFamily: 'Outfit', fontSize: 11, color: '#a08060', marginTop: 2 }}>
              Обновляется каждые 30 секунд
            </p>
          </div>
        </div>

        {/* Timer ring */}
        <div className="flex items-center gap-4 mt-8">
          <div style={{ position: 'relative', width: 56, height: 56 }}>
            <svg width="56" height="56" style={{ transform: 'rotate(-90deg)' }}>
              <circle cx="28" cy="28" r="22" fill="none" stroke="#2d1a11" strokeWidth="4"/>
              <circle cx="28" cy="28" r="22" fill="none" stroke="#d47c3a" strokeWidth="4"
                strokeDasharray={`${circumference}`} strokeDashoffset={dashOffset}
                strokeLinecap="round" style={{ transition: 'stroke-dashoffset 1s linear' }}/>
            </svg>
            <div style={{ position: 'absolute', inset: 0, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
              <span style={{ fontFamily: 'Outfit', fontSize: 14, color: '#f5edd8', fontWeight: 700 }}>{timeLeft}</span>
            </div>
          </div>
          <div>
            <p style={{ fontFamily: 'Outfit', fontSize: 13, color: '#f5edd8', fontWeight: 600 }}>Код одноразовый</p>
            <p style={{ fontFamily: 'Outfit', fontSize: 12, color: '#a08060' }}>Обновится через {timeLeft} сек</p>
          </div>
        </div>
      </div>

      <div className="px-6 pb-8 w-full">
        <div style={{
          background: '#2d1a11', borderRadius: 16, padding: '14px 16px',
          border: '1.5px solid #3d2415', display: 'flex', alignItems: 'center', gap: 12
        }}>
          <span style={{ fontSize: 24 }}>ℹ️</span>
          <p style={{ fontFamily: 'Outfit', fontSize: 13, color: '#a08060', lineHeight: 1.4 }}>
            Бариста сканирует ваш QR через приложение. Один кофе — один скан.
          </p>
        </div>
      </div>
    </div>
  )
}

// ─── Counter Tab ──────────────────────────────────────────────────────────────

function CounterTab() {
  const total = 23
  const used = 7
  const remaining = total - used
  const todayUsed = 1
  const todayMax = 2
  const [animValue, setAnimValue] = useState(0)

  useEffect(() => {
    const t = setTimeout(() => setAnimValue(remaining), 300)
    return () => clearTimeout(t)
  }, [])

  const arc = (value: number, max: number) => {
    const pct = value / max
    const r = 90
    const circumference = 2 * Math.PI * r
    return circumference * (1 - pct)
  }

  return (
    <div className="h-full overflow-y-auto" style={{ background: '#1a0f0a' }}>
      <div className="px-5 pt-14 pb-2">
        <p style={{ fontFamily: 'Outfit', fontSize: 12, color: '#a08060', letterSpacing: 0.5 }}>МОИ КОФЕ</p>
        <h1 style={{ fontFamily: 'Fraunces, serif', fontSize: 24, color: '#f5edd8', fontWeight: 600 }}>Счётчик подписки</h1>
      </div>

      {/* Big donut counter */}
      <div className="flex flex-col items-center py-6">
        <div style={{ position: 'relative', width: 220, height: 220 }} className="counter-bounce">
          <svg width="220" height="220" style={{ transform: 'rotate(-90deg)' }}>
            {/* Track */}
            <circle cx="110" cy="110" r="90" fill="none" stroke="#2d1a11" strokeWidth="14"/>
            {/* Progress */}
            <circle cx="110" cy="110" r="90" fill="none"
              stroke="url(#amberGrad)" strokeWidth="14"
              strokeDasharray={`${2 * Math.PI * 90}`}
              strokeDashoffset={arc(animValue, total)}
              strokeLinecap="round"
              style={{ transition: 'stroke-dashoffset 1.2s cubic-bezier(0.34,1.56,0.64,1)' }}
            />
            <defs>
              <linearGradient id="amberGrad" x1="0" y1="0" x2="1" y2="0">
                <stop offset="0%" stopColor="#d47c3a"/>
                <stop offset="100%" stopColor="#e8954d"/>
              </linearGradient>
            </defs>
          </svg>
          <div style={{ position: 'absolute', inset: 0, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center' }}>
            <span style={{ fontFamily: 'Fraunces, serif', fontSize: 56, color: '#f5edd8', fontWeight: 700, lineHeight: 1 }}>
              {animValue}
            </span>
            <span style={{ fontFamily: 'Outfit', fontSize: 14, color: '#a08060' }}>из {total} осталось</span>
          </div>
        </div>
      </div>

      {/* Today's allowance */}
      <div className="px-5 mb-4">
        <div style={{ background: '#2d1a11', borderRadius: 20, padding: 20, border: '1.5px solid #3d2415' }}>
          <p style={{ fontFamily: 'Outfit', fontSize: 12, color: '#a08060', letterSpacing: 0.5, marginBottom: 12 }}>СЕГОДНЯ</p>
          <div className="flex gap-3">
            {Array.from({ length: todayMax }).map((_, i) => (
              <div key={i} style={{
                flex: 1, padding: '14px', borderRadius: 14,
                background: i < todayUsed ? 'linear-gradient(135deg, #d47c3a22, #d47c3a11)' : '#3d2415',
                border: `2px solid ${i < todayUsed ? '#d47c3a' : '#5c3318'}`,
                display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 6
              }}>
                <span style={{ fontSize: 28, filter: i < todayUsed ? 'grayscale(0.3)' : 'grayscale(1) brightness(0.5)' }}>☕</span>
                <span style={{ fontFamily: 'Outfit', fontSize: 11, color: i < todayUsed ? '#d47c3a' : '#5c3318', fontWeight: 600 }}>
                  {i < todayUsed ? 'Использован' : 'Доступен'}
                </span>
              </div>
            ))}
          </div>
          <p style={{ fontFamily: 'Outfit', fontSize: 12, color: '#5c3318', marginTop: 12, textAlign: 'center' }}>
            Лимит: 2 кофе в день в рабочие дни
          </p>
        </div>
      </div>

      {/* Stats grid */}
      <div className="px-5 grid grid-cols-2 gap-3 mb-4">
        {[
          { label: 'Использовано', value: used, icon: '✅', color: '#7a9e7e' },
          { label: 'Осталось', value: remaining, icon: '☕', color: '#d47c3a' },
          { label: 'Дней до конца', value: 18, icon: '📅', color: '#a08060' },
          { label: 'Кофеен посещено', value: 3, icon: '📍', color: '#c4756a' },
        ].map(s => (
          <div key={s.label} style={{ background: '#2d1a11', borderRadius: 16, padding: '16px', border: '1.5px solid #3d2415' }}>
            <span style={{ fontSize: 20 }}>{s.icon}</span>
            <p style={{ fontFamily: 'Fraunces, serif', fontSize: 28, color: s.color, fontWeight: 700, marginTop: 4 }}>{s.value}</p>
            <p style={{ fontFamily: 'Outfit', fontSize: 12, color: '#a08060' }}>{s.label}</p>
          </div>
        ))}
      </div>

      {/* Subscription info */}
      <div className="px-5 pb-8">
        <div style={{ background: 'linear-gradient(135deg, #2d1a11, #3d2415)', borderRadius: 20, padding: 20, border: '1.5px solid #d47c3a44' }}>
          <div className="flex items-center justify-between">
            <div>
              <p style={{ fontFamily: 'Outfit', fontSize: 12, color: '#a08060', letterSpacing: 0.5 }}>ПОДПИСКА</p>
              <p style={{ fontFamily: 'Fraunces, serif', fontSize: 20, color: '#f5edd8', fontWeight: 600, marginTop: 4 }}>Plus — 23 кофе</p>
              <p style={{ fontFamily: 'Outfit', fontSize: 13, color: '#a08060', marginTop: 2 }}>Действует до 31 августа 2026</p>
            </div>
            <div style={{ textAlign: 'right' }}>
              <p style={{ fontFamily: 'Fraunces, serif', fontSize: 22, color: '#d47c3a', fontWeight: 700 }}>18 900 ₸</p>
              <p style={{ fontFamily: 'Outfit', fontSize: 11, color: '#5c3318' }}>в месяц</p>
            </div>
          </div>
          <div style={{ marginTop: 14, background: '#1a0f0a44', borderRadius: 8, height: 6 }}>
            <div style={{ width: `${(used / total) * 100}%`, height: '100%', borderRadius: 8, background: 'linear-gradient(90deg, #d47c3a, #e8954d)', transition: 'width 1s ease' }}/>
          </div>
          <p style={{ fontFamily: 'Outfit', fontSize: 11, color: '#5c3318', marginTop: 6 }}>
            {used} из {total} использовано
          </p>
        </div>
      </div>
    </div>
  )
}

// ─── Profile Tab ──────────────────────────────────────────────────────────────

function ProfileTab() {
  const [activePlan, setActivePlan] = useState('plus')
  const [showPlans, setShowPlans] = useState(false)
  const [avatar, setAvatar] = useState('https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200&h=200&fit=crop&auto=format')

  return (
    <div className="h-full overflow-y-auto" style={{ background: '#1a0f0a' }}>
      <div className="px-5 pt-14">
        {/* Profile header */}
        <div className="flex items-center gap-4 mb-8">
          <div style={{ position: 'relative' }}>
            <img src={avatar} alt="Аватар" style={{ width: 72, height: 72, borderRadius: 22, objectFit: 'cover', border: '2px solid #d47c3a' }}/>
            <button
              onClick={() => setAvatar(`https://images.unsplash.com/photo-${['1438761681033-6461ffad8d80','1472099645785-5658abf4ff4e','1500648767791-00dcc994a43e'][Math.floor(Math.random()*3)]}?w=200&h=200&fit=crop&auto=format`)}
              style={{
                position: 'absolute', bottom: -4, right: -4,
                width: 26, height: 26, borderRadius: 8,
                background: '#d47c3a', border: '2px solid #1a0f0a',
                display: 'flex', alignItems: 'center', justifyContent: 'center',
                cursor: 'pointer', fontSize: 12
              }}>
              ✏️
            </button>
          </div>
          <div>
            <p style={{ fontFamily: 'Fraunces, serif', fontSize: 22, color: '#f5edd8', fontWeight: 600 }}>Алибек Сейтов</p>
            <p style={{ fontFamily: 'Outfit', fontSize: 13, color: '#a08060' }}>+7 777 123 45 67</p>
            <div style={{ display: 'inline-flex', alignItems: 'center', gap: 4, marginTop: 4, background: '#2d1a11', borderRadius: 20, padding: '3px 10px', border: '1px solid #3d2415' }}>
              <span style={{ fontSize: 10 }}>🏙</span>
              <span style={{ fontFamily: 'Outfit', fontSize: 11, color: '#a08060' }}>Алматы</span>
            </div>
          </div>
        </div>

        {/* Current plan */}
        <div style={{ background: 'linear-gradient(135deg, #2d1a11, #3d2415)', borderRadius: 20, padding: 20, marginBottom: 20, border: '1.5px solid #d47c3a44' }}>
          <div className="flex items-center justify-between mb-3">
            <p style={{ fontFamily: 'Outfit', fontSize: 12, color: '#a08060', letterSpacing: 0.5 }}>АКТИВНАЯ ПОДПИСКА</p>
            <span style={{ background: '#7a9e7e', color: '#fff', fontFamily: 'Outfit', fontSize: 10, fontWeight: 700, padding: '2px 8px', borderRadius: 20 }}>Популярный</span>
          </div>
          <div className="flex items-end justify-between">
            <div>
              <p style={{ fontFamily: 'Fraunces, serif', fontSize: 24, color: '#f5edd8', fontWeight: 700 }}>Plus</p>
              <p style={{ fontFamily: 'Outfit', fontSize: 13, color: '#a08060' }}>23 кофе · действует до 31 авг</p>
            </div>
            <p style={{ fontFamily: 'Fraunces, serif', fontSize: 22, color: '#d47c3a', fontWeight: 700 }}>18 900 ₸</p>
          </div>
          <button onClick={() => setShowPlans(!showPlans)} style={{
            marginTop: 14, width: '100%', padding: '12px', borderRadius: 12,
            background: '#d47c3a', color: '#1a0f0a', fontFamily: 'Outfit', fontSize: 14, fontWeight: 600,
            border: 'none', cursor: 'pointer'
          }}>
            {showPlans ? 'Скрыть тарифы' : 'Сменить тариф'}
          </button>
        </div>

        {/* Plan selector */}
        {showPlans && (
          <div className="mb-5 flex flex-col gap-3" style={{ animation: 'fadeUp 0.4s ease both' }}>
            {PLANS.map(p => (
              <button key={p.id} onClick={() => { setActivePlan(p.id); setShowPlans(false) }} style={{
                display: 'flex', alignItems: 'center', justifyContent: 'space-between',
                padding: '16px 18px', borderRadius: 16,
                background: activePlan === p.id ? '#2d1a11' : '#1e1208',
                border: `2px solid ${activePlan === p.id ? p.color : '#3d2415'}`,
                cursor: 'pointer', textAlign: 'left', width: '100%'
              }}>
                <div>
                  <p style={{ fontFamily: 'Fraunces, serif', fontSize: 18, color: '#f5edd8', fontWeight: 600 }}>{p.name}</p>
                  <p style={{ fontFamily: 'Outfit', fontSize: 12, color: '#a08060' }}>{p.coffees} кофе в месяц</p>
                </div>
                <div style={{ textAlign: 'right' }}>
                  <p style={{ fontFamily: 'Outfit', fontSize: 16, color: p.color, fontWeight: 700 }}>{p.price.toLocaleString()} ₸</p>
                  {p.badge && <span style={{ fontFamily: 'Outfit', fontSize: 10, color: p.color, fontWeight: 600 }}>{p.badge}</span>}
                </div>
              </button>
            ))}
          </div>
        )}

        {/* Settings list */}
        <div style={{ background: '#2d1a11', borderRadius: 20, border: '1.5px solid #3d2415', marginBottom: 16, overflow: 'hidden' }}>
          {[
            { icon: '👤', label: 'Изменить данные', sub: 'Имя, пол, город' },
            { icon: '🔔', label: 'Уведомления', sub: 'Настройки рассылки' },
            { icon: '🔒', label: 'Безопасность', sub: 'Номер телефона' },
          ].map((item, i, arr) => (
            <div key={item.label} style={{ borderBottom: i < arr.length - 1 ? '1px solid #3d2415' : 'none' }}>
              <button style={{ width: '100%', padding: '14px 16px', display: 'flex', alignItems: 'center', gap: 14, background: 'none', border: 'none', cursor: 'pointer' }}>
                <span style={{ fontSize: 20, width: 32, textAlign: 'center' }}>{item.icon}</span>
                <div style={{ flex: 1, textAlign: 'left' }}>
                  <p style={{ fontFamily: 'Outfit', fontSize: 14, color: '#f5edd8', fontWeight: 500 }}>{item.label}</p>
                  <p style={{ fontFamily: 'Outfit', fontSize: 12, color: '#a08060' }}>{item.sub}</p>
                </div>
                <span style={{ color: '#5c3318', fontSize: 16 }}>›</span>
              </button>
            </div>
          ))}
        </div>

        <div style={{ background: '#2d1a11', borderRadius: 20, border: '1.5px solid #3d2415', marginBottom: 16, overflow: 'hidden' }}>
          {[
            { icon: '📜', label: 'Условия использования' },
            { icon: '🛡', label: 'Политика конфиденциальности' },
            { icon: '💬', label: 'Поддержка' },
          ].map((item, i, arr) => (
            <div key={item.label} style={{ borderBottom: i < arr.length - 1 ? '1px solid #3d2415' : 'none' }}>
              <button style={{ width: '100%', padding: '14px 16px', display: 'flex', alignItems: 'center', gap: 14, background: 'none', border: 'none', cursor: 'pointer' }}>
                <span style={{ fontSize: 20, width: 32, textAlign: 'center' }}>{item.icon}</span>
                <div style={{ flex: 1, textAlign: 'left' }}>
                  <p style={{ fontFamily: 'Outfit', fontSize: 14, color: '#f5edd8', fontWeight: 500 }}>{item.label}</p>
                </div>
                <span style={{ color: '#5c3318', fontSize: 16 }}>›</span>
              </button>
            </div>
          ))}
        </div>

        {/* Danger zone */}
        <div style={{ background: '#2d1a11', borderRadius: 20, border: '1.5px solid #3d2415', marginBottom: 24, overflow: 'hidden' }}>
          <button style={{ width: '100%', padding: '14px 16px', display: 'flex', alignItems: 'center', gap: 14, background: 'none', border: 'none', cursor: 'pointer', borderBottom: '1px solid #3d2415' }}>
            <span style={{ fontSize: 20, width: 32, textAlign: 'center' }}>🚪</span>
            <p style={{ fontFamily: 'Outfit', fontSize: 14, color: '#f5edd8', fontWeight: 500 }}>Выйти из аккаунта</p>
          </button>
          <button style={{ width: '100%', padding: '14px 16px', display: 'flex', alignItems: 'center', gap: 14, background: 'none', border: 'none', cursor: 'pointer' }}>
            <span style={{ fontSize: 20, width: 32, textAlign: 'center' }}>🗑</span>
            <p style={{ fontFamily: 'Outfit', fontSize: 14, color: '#c4756a', fontWeight: 500 }}>Удалить аккаунт</p>
          </button>
        </div>

        <div style={{ height: 20 }}/>
      </div>
    </div>
  )
}

// ─── Bottom Navigation ────────────────────────────────────────────────────────

function BottomNav({ tab, setTab }: { tab: Tab; setTab: (t: Tab) => void }) {
  const tabs: { id: Tab; icon: string; label: string }[] = [
    { id: 'map', icon: '🗺', label: 'Карта' },
    { id: 'qr', icon: '⬡', label: 'QR' },
    { id: 'counter', icon: '☕', label: 'Кофе' },
    { id: 'profile', icon: '👤', label: 'Профиль' },
  ]

  return (
    <div style={{
      position: 'absolute', bottom: 0, left: 0, right: 0,
      background: '#1e1208',
      borderTop: '1px solid #3d2415',
      paddingBottom: 24,
      paddingTop: 8,
      display: 'flex', alignItems: 'center', justifyContent: 'space-around',
      zIndex: 10
    }}>
      {tabs.map(t => {
        const isQR = t.id === 'qr'
        const isActive = tab === t.id

        if (isQR) return (
          <button key={t.id} onClick={() => setTab(t.id)} style={{
            display: 'flex', flexDirection: 'column', alignItems: 'center',
            background: 'none', border: 'none', cursor: 'pointer',
            position: 'relative', marginTop: -24
          }}>
            <div style={{
              width: 64, height: 64, borderRadius: 20,
              background: 'linear-gradient(135deg, #d47c3a, #e8954d)',
              display: 'flex', alignItems: 'center', justifyContent: 'center',
              boxShadow: isActive ? '0 0 24px #d47c3a88' : '0 8px 24px #d47c3a44',
              border: '3px solid #1e1208',
              fontSize: 28,
              transition: 'box-shadow 0.3s, transform 0.2s',
              transform: isActive ? 'scale(1.08)' : 'scale(1)',
              animation: isActive ? 'pulse-ring 2s ease-in-out infinite' : 'none'
            }}>
              {/* QR icon */}
              <svg width="28" height="28" viewBox="0 0 28 28" fill="none">
                <rect x="2" y="2" width="10" height="10" rx="2" stroke="#1a0f0a" strokeWidth="2"/>
                <rect x="5" y="5" width="4" height="4" fill="#1a0f0a"/>
                <rect x="16" y="2" width="10" height="10" rx="2" stroke="#1a0f0a" strokeWidth="2"/>
                <rect x="19" y="5" width="4" height="4" fill="#1a0f0a"/>
                <rect x="2" y="16" width="10" height="10" rx="2" stroke="#1a0f0a" strokeWidth="2"/>
                <rect x="5" y="19" width="4" height="4" fill="#1a0f0a"/>
                <rect x="16" y="16" width="4" height="4" fill="#1a0f0a"/>
                <rect x="22" y="16" width="4" height="4" fill="#1a0f0a"/>
                <rect x="16" y="22" width="4" height="4" fill="#1a0f0a"/>
                <rect x="22" y="22" width="4" height="4" fill="#1a0f0a"/>
              </svg>
            </div>
            <span style={{ fontFamily: 'Outfit', fontSize: 10, color: '#d47c3a', fontWeight: 600, marginTop: 6 }}>QR</span>
          </button>
        )

        return (
          <button key={t.id} onClick={() => setTab(t.id)} style={{
            display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 4,
            background: 'none', border: 'none', cursor: 'pointer',
            padding: '4px 12px',
            transition: 'transform 0.2s',
            transform: isActive ? 'scale(1.1)' : 'scale(1)'
          }}>
            <div style={{
              width: 40, height: 40, borderRadius: 14,
              background: isActive ? '#2d1a11' : 'none',
              border: isActive ? '1.5px solid #5c3318' : '1.5px solid transparent',
              display: 'flex', alignItems: 'center', justifyContent: 'center',
              fontSize: 18, transition: 'all 0.2s'
            }}>
              {t.icon}
            </div>
            <span style={{
              fontFamily: 'Outfit', fontSize: 10, fontWeight: isActive ? 600 : 400,
              color: isActive ? '#d47c3a' : '#5c3318'
            }}>
              {t.label}
            </span>
          </button>
        )
      })}
    </div>
  )
}

// ─── Main App ─────────────────────────────────────────────────────────────────

function MainApp() {
  const [tab, setTab] = useState<Tab>('qr')

  return (
    <div style={{ position: 'relative', height: '100%', background: '#1a0f0a', overflow: 'hidden' }}>
      <div style={{ height: 'calc(100% - 90px)', overflowY: 'auto' }}>
        {tab === 'map' && <MapTab/>}
        {tab === 'qr' && <QRTab/>}
        {tab === 'counter' && <CounterTab/>}
        {tab === 'profile' && <ProfileTab/>}
      </div>
      <BottomNav tab={tab} setTab={setTab}/>
    </div>
  )
}

// ─── Root ─────────────────────────────────────────────────────────────────────

export default function App() {
  const [screen, setScreen] = useState<Screen>('splash')

  return (
    <div style={{
      display: 'flex', alignItems: 'center', justifyContent: 'center',
      minHeight: '100vh', background: '#0d0704', padding: '0 0'
    }}>
      {/* Mobile frame */}
      <div style={{
        width: 390, height: '100dvh', maxHeight: 844,
        position: 'relative', overflow: 'hidden',
        background: '#1a0f0a',
        borderRadius: window.innerWidth > 500 ? 48 : 0,
        boxShadow: window.innerWidth > 500 ? '0 40px 120px #00000090, inset 0 0 0 1px #3d241544' : 'none',
      }}>
        {screen === 'splash' && <SplashScreen onDone={() => setScreen('onboarding')}/>}
        {screen === 'onboarding' && <OnboardingScreen onDone={() => setScreen('auth')}/>}
        {screen === 'auth' && <AuthScreen onLogin={() => setScreen('main')} onRegister={() => setScreen('register')}/>}
        {screen === 'register' && <RegisterScreen onSuccess={() => setScreen('main')}/>}
        {screen === 'main' && <MainApp/>}
      </div>
    </div>
  )
}
