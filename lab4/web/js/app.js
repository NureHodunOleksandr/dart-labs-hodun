const state = {
  lessons: [],
  view: localStorage.getItem('schedule-view') || 'table',
};

const dayNames = ['', 'Понеділок', 'Вівторок', 'Середа', 'Четвер', 'П’ятниця', 'Субота'];
const typeNames = { лк: 'Лекція', пз: 'Практичне', лб: 'Лабораторне' };

const elements = {
  schedule: document.querySelector('#schedule-content'),
  loading: document.querySelector('#loading'),
  error: document.querySelector('#error-state'),
  empty: document.querySelector('#empty-state'),
  search: document.querySelector('#search'),
  day: document.querySelector('#day-filter'),
  type: document.querySelector('#type-filter'),
  sort: document.querySelector('#sort-filter'),
  clear: document.querySelector('#clear-filters'),
  retry: document.querySelector('#retry'),
  modal: document.querySelector('#lesson-modal'),
  form: document.querySelector('#lesson-form'),
  formError: document.querySelector('#form-error'),
  submit: document.querySelector('#submit-button'),
  toast: document.querySelector('#toast'),
  toastText: document.querySelector('#toast-text'),
};

function escapeHtml(value) {
  return String(value ?? '').replace(/[&<>'"]/g, (char) => ({
    '&': '&amp;', '<': '&lt;', '>': '&gt;', "'": '&#39;', '"': '&quot;',
  })[char]);
}

function minutesFromTime(time) {
  const match = /^([01]?\d|2[0-3]):([0-5]\d)$/.exec(time || '');
  return match ? Number(match[1]) * 60 + Number(match[2]) : 0;
}

function setLoading(isLoading) {
  elements.loading.classList.toggle('hidden', !isLoading);
  elements.schedule.classList.toggle('hidden', isLoading);
}

function showToast(message, isError = false) {
  elements.toastText.textContent = message;
  elements.toast.classList.toggle('error', isError);
  elements.toast.classList.add('visible');
  window.clearTimeout(showToast.timer);
  showToast.timer = window.setTimeout(() => elements.toast.classList.remove('visible'), 3200);
}

function updateStats() {
  const subjects = new Set(state.lessons.map((lesson) => lesson.subject));
  const teachers = new Set(state.lessons.map((lesson) => lesson.teacher));
  const jsDay = new Date().getDay();
  const today = jsDay === 0 ? 7 : jsDay;

  document.querySelector('#stat-total').textContent = String(state.lessons.length);
  document.querySelector('#stat-subjects').textContent = String(subjects.size);
  document.querySelector('#stat-teachers').textContent = String(teachers.size);
  document.querySelector('#stat-today').textContent = String(
    today >= 1 && today <= 6
      ? state.lessons.filter((lesson) => Number(lesson.day) === today).length
      : 0,
  );
}

function getFilteredLessons() {
  const search = elements.search.value.trim().toLowerCase();
  const day = elements.day.value;
  const type = elements.type.value;
  const direction = elements.sort.value;

  return state.lessons
    .filter((lesson) => !day || Number(lesson.day) === Number(day))
    .filter((lesson) => !type || lesson.type === type)
    .filter((lesson) => {
      if (!search) return true;
      return [lesson.subject, lesson.teacher, lesson.room]
        .some((value) => String(value).toLowerCase().includes(search));
    })
    .sort((first, second) => {
      const a = minutesFromTime(first.time);
      const b = minutesFromTime(second.time);
      return direction === 'desc' ? b - a : a - b;
    });
}

function typeBadge(type) {
  return `<span class="type-badge type-${escapeHtml(type)}">${escapeHtml(typeNames[type] || type)}</span>`;
}

function renderTable(lessons) {
  elements.schedule.innerHTML = `
    <div class="schedule-table-wrap">
      <table class="schedule-table">
        <thead><tr><th>Дисципліна</th><th>Викладач</th><th>Тип</th><th>День</th><th>Час</th><th>Аудиторія</th></tr></thead>
        <tbody>
          ${lessons.map((lesson) => `
            <tr>
              <td class="subject-cell"><strong>${escapeHtml(lesson.subject)}</strong><small>ID ${escapeHtml(lesson.id)}</small></td>
              <td>${escapeHtml(lesson.teacher)}</td>
              <td>${typeBadge(lesson.type)}</td>
              <td>${escapeHtml(dayNames[Number(lesson.day)] || lesson.day)}</td>
              <td><strong>${escapeHtml(lesson.time)}</strong></td>
              <td>${escapeHtml(lesson.room)}</td>
            </tr>
          `).join('')}
        </tbody>
      </table>
    </div>`;
}

function renderCards(lessons) {
  elements.schedule.innerHTML = `
    <div class="cards-grid">
      ${lessons.map((lesson) => `
        <article class="lesson-card">
          <div class="card-top">
            <h3>${escapeHtml(lesson.subject)}</h3>
            ${typeBadge(lesson.type)}
          </div>
          <div class="card-meta">
            <span>Викладач<strong>${escapeHtml(lesson.teacher)}</strong></span>
            <span>Аудиторія<strong>${escapeHtml(lesson.room)}</strong></span>
            <span>День<strong>${escapeHtml(dayNames[Number(lesson.day)] || lesson.day)}</strong></span>
            <span>Час<strong>${escapeHtml(lesson.time)}</strong></span>
          </div>
        </article>
      `).join('')}
    </div>`;
}

function render() {
  const lessons = getFilteredLessons();
  elements.error.classList.add('hidden');
  elements.empty.classList.toggle('hidden', lessons.length !== 0);
  elements.schedule.classList.toggle('hidden', lessons.length === 0);

  if (!lessons.length) {
    elements.schedule.innerHTML = '';
    return;
  }

  if (state.view === 'cards') renderCards(lessons);
  else renderTable(lessons);
}

async function loadLessons() {
  setLoading(true);
  elements.error.classList.add('hidden');
  elements.empty.classList.add('hidden');

  const controller = new AbortController();
  const timeout = window.setTimeout(() => controller.abort(), 8000);

  try {
    const response = await fetch('/items', { headers: { Accept: 'application/json' }, signal: controller.signal });
    if (!response.ok) {
      const body = await response.json().catch(() => ({}));
      throw new Error(body.error || `Помилка сервера: ${response.status}`);
    }
    const lessons = await response.json();
    if (!Array.isArray(lessons)) throw new Error('Сервер повернув некоректний формат даних');
    state.lessons = lessons;
    updateStats();
    setLoading(false);
    render();
  } catch (error) {
    setLoading(false);
    elements.error.classList.remove('hidden');
    elements.schedule.classList.add('hidden');
    if (error.name === 'AbortError') {
      elements.error.querySelector('p').textContent = 'Перевищено час очікування відповіді сервера.';
    }
  } finally {
    window.clearTimeout(timeout);
  }
}

function openModal() {
  elements.formError.classList.add('hidden');
  elements.form.reset();
  elements.form.elements.day.value = '1';
  elements.form.elements.time.value = '09:00';
  elements.modal.showModal();
  window.setTimeout(() => elements.form.elements.subject.focus(), 50);
}

function closeModal() {
  elements.modal.close();
}

function makeId() {
  if (window.crypto?.randomUUID) {
    return window.crypto.randomUUID().replaceAll('-', '').slice(0, 12);
  }
  return `lesson-${Date.now().toString(36)}-${Math.random().toString(36).slice(2, 8)}`;
}

async function submitLesson(event) {
  event.preventDefault();
  elements.formError.classList.add('hidden');

  const data = new FormData(elements.form);
  const lesson = {
    id: makeId(),
    subject: String(data.get('subject')).trim(),
    teacher: String(data.get('teacher')).trim(),
    type: String(data.get('type')),
    day: Number(data.get('day')),
    time: String(data.get('time')).trim(),
    room: String(data.get('room')).trim(),
  };

  if (!lesson.subject || !lesson.teacher || !lesson.room || !lesson.time) {
    elements.formError.textContent = 'Заповніть усі поля форми.';
    elements.formError.classList.remove('hidden');
    return;
  }

  elements.submit.disabled = true;
  elements.submit.querySelector('span').textContent = 'Збереження…';

  try {
    const response = await fetch('/items', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', Accept: 'application/json' },
      body: JSON.stringify(lesson),
    });
    const body = await response.json().catch(() => ({}));
    if (!response.ok) throw new Error(body.error || `Помилка сервера: ${response.status}`);

    closeModal();
    await loadLessons();
    showToast('Заняття успішно додано');
  } catch (error) {
    elements.formError.textContent = error.message || 'Не вдалося зберегти заняття.';
    elements.formError.classList.remove('hidden');
  } finally {
    elements.submit.disabled = false;
    elements.submit.querySelector('span').textContent = 'Зберегти заняття';
  }
}

function applyTheme(theme) {
  document.documentElement.dataset.theme = theme;
  localStorage.setItem('schedule-theme', theme);
  document.querySelector('#theme-toggle').setAttribute(
    'aria-label',
    theme === 'dark' ? 'Увімкнути світлу тему' : 'Увімкнути темну тему',
  );
}

const savedTheme = localStorage.getItem('schedule-theme');
applyTheme(savedTheme || (matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'light'));

document.querySelector('#theme-toggle').addEventListener('click', () => {
  applyTheme(document.documentElement.dataset.theme === 'dark' ? 'light' : 'dark');
});
document.querySelector('#open-modal').addEventListener('click', openModal);
document.querySelector('#close-modal').addEventListener('click', closeModal);
document.querySelector('#cancel-modal').addEventListener('click', closeModal);
elements.form.addEventListener('submit', submitLesson);
elements.retry.addEventListener('click', loadLessons);
[elements.search, elements.day, elements.type, elements.sort].forEach((control) => {
  control.addEventListener(control === elements.search ? 'input' : 'change', render);
});
elements.clear.addEventListener('click', () => {
  elements.search.value = '';
  elements.day.value = '';
  elements.type.value = '';
  elements.sort.value = 'asc';
  render();
});

document.querySelectorAll('[data-view]').forEach((button) => {
  button.classList.toggle('active', button.dataset.view === state.view);
  button.addEventListener('click', () => {
    state.view = button.dataset.view;
    localStorage.setItem('schedule-view', state.view);
    document.querySelectorAll('[data-view]').forEach((item) => item.classList.toggle('active', item === button));
    render();
  });
});

elements.modal.addEventListener('click', (event) => {
  if (event.target === elements.modal) closeModal();
});

loadLessons();
