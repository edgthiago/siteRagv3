/**
 * RagnaVerse - Sistema JavaScript Premium
 * Performance otimizada, cache inteligente e UX moderna
 */

class RagnaVerse {
    constructor() {
        this.currentSlide = 0;
        this.slides = [];
        this.apiCache = new Map();
        this.cacheTimeout = 60000; // 1 minuto
        
        this.init();
    }
    
    init() {
        this.registerServiceWorker();
        this.initAnimations();
        this.initSlider();
        this.initNavbar();
        this.initLightbox();
        this.initTimers();
        this.loadServerStatus();
        this.initIntersectionObserver();
        
        // Atualizar dados a cada minuto
        setInterval(() => this.loadServerStatus(), 60000);
    }
    
    // Service Worker para cache
    async registerServiceWorker() {
        if ('serviceWorker' in navigator) {
            try {
                await navigator.serviceWorker.register('/sw.js');
                console.log('Service Worker registrado');
            } catch (error) {
                console.log('Erro ao registrar Service Worker:', error);
            }
        }
    }
    
    // Animações otimizadas com Intersection Observer
    initIntersectionObserver() {
        const observer = new IntersectionObserver((entries) => {
            entries.forEach(entry => {
                if (entry.isIntersecting) {
                    entry.target.classList.add('show');
                    observer.unobserve(entry.target);
                }
            });
        }, { threshold: 0.1 });
        
        document.querySelectorAll('.fade-in, .news-card, .banner-card, .diferencial-card').forEach(el => {
            observer.observe(el);
        });
    }
    
    // Animações de entrada
    initAnimations() {
        document.querySelectorAll('.news-card, .banner-card, .diferencial-card').forEach((el, i) => {
            setTimeout(() => {
                el.classList.add('show');
            }, 200 + i * 180);
        });
    }
    
    // Slider melhorado
    initSlider() {
        this.slides = document.querySelectorAll('.slider-slide');
        const nextBtn = document.querySelector('.slider-btn.next');
        const prevBtn = document.querySelector('.slider-btn.prev');
        
        if (!this.slides.length) return;
        
        // Touch/swipe support
        let startX = 0;
        let endX = 0;
        
        const sliderContainer = document.querySelector('.slider-container');
        if (sliderContainer) {
            sliderContainer.addEventListener('touchstart', e => {
                startX = e.touches[0].clientX;
            });
            
            sliderContainer.addEventListener('touchend', e => {
                endX = e.changedTouches[0].clientX;
                if (startX - endX > 50) this.nextSlide();
                if (endX - startX > 50) this.prevSlide();
            });
        }
        
        nextBtn?.addEventListener('click', () => this.nextSlide());
        prevBtn?.addEventListener('click', () => this.prevSlide());
        
        // Auto-slide com pause no hover
        const reduceMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
        let autoSlideInterval = reduceMotion ? null : setInterval(() => this.nextSlide(), 6000);
        
        sliderContainer?.addEventListener('mouseenter', () => {
            clearInterval(autoSlideInterval);
        });
        
        sliderContainer?.addEventListener('mouseleave', () => {
            if (!reduceMotion) autoSlideInterval = setInterval(() => this.nextSlide(), 6000);
        });
    }
    
    nextSlide() {
        this.currentSlide = (this.currentSlide + 1) % this.slides.length;
        this.showSlide(this.currentSlide);
    }
    
    prevSlide() {
        this.currentSlide = (this.currentSlide - 1 + this.slides.length) % this.slides.length;
        this.showSlide(this.currentSlide);
    }
    
    showSlide(idx) {
        this.slides.forEach((slide, i) => {
            slide.classList.toggle('active', i === idx);
        });
    }
    
    // Navbar sticky otimizada
    initNavbar() {
        let ticking = false;
        const navbar = document.querySelector('.navbar');
        
        const updateNavbar = () => {
            if (window.scrollY > 30) {
                navbar?.classList.add('scrolled');
            } else {
                navbar?.classList.remove('scrolled');
            }
            ticking = false;
        };
        
        window.addEventListener('scroll', () => {
            if (!ticking) {
                requestAnimationFrame(updateNavbar);
                ticking = true;
            }
        });
    }
    
    // Lightbox melhorado
    initLightbox() {
        document.querySelectorAll('.galeria-item').forEach(item => {
            item.addEventListener('click', (e) => {
                e.preventDefault();
                this.openLightbox(item);
            });
        });
    }
    
    openLightbox(item) {
        const isVideo = item.href.includes('youtube.com');
        const src = item.href;
        const title = item.getAttribute('data-title') || '';
        
        const modal = document.createElement('div');
        modal.className = 'lightbox-modal';
        modal.style.cssText = `
            position: fixed; top: 0; left: 0; right: 0; bottom: 0;
            background: rgba(0,0,0,0.9); display: flex;
            align-items: center; justify-content: center;
            z-index: 9999; opacity: 0; transition: opacity 0.3s;
        `;
        
        const content = document.createElement('div');
        content.style.cssText = 'max-width: 90vw; max-height: 80vh; position: relative;';
        
        if (isVideo) {
            const iframe = document.createElement('iframe');
            iframe.src = src.replace('watch?v=', 'embed/');
            iframe.style.cssText = 'width: 800px; height: 450px; max-width: 90vw; max-height: 50vh; border: none; border-radius: 12px;';
            content.appendChild(iframe);
        } else {
            const img = document.createElement('img');
            img.src = src;
            img.style.cssText = 'max-width: 100%; max-height: 70vh; border-radius: 12px; box-shadow: 0 2px 16px #00fff744;';
            content.appendChild(img);
        }
        
        if (title) {
            const titleEl = document.createElement('div');
            titleEl.textContent = title;
            titleEl.style.cssText = 'color: #fff; text-align: center; margin-top: 8px; font-size: 1.1em;';
            content.appendChild(titleEl);
        }
        
        // Botão fechar
        const closeBtn = document.createElement('button');
        closeBtn.innerHTML = '×';
        closeBtn.style.cssText = `
            position: absolute; top: -40px; right: 0;
            background: none; border: none; color: white;
            font-size: 2em; cursor: pointer; padding: 5px;
        `;
        closeBtn.onclick = () => this.closeLightbox(modal);
        content.appendChild(closeBtn);
        
        modal.appendChild(content);
        modal.onclick = (e) => {
            if (e.target === modal) this.closeLightbox(modal);
        };
        
        document.body.appendChild(modal);
        
        // Animação de entrada
        setTimeout(() => {
            modal.style.opacity = '1';
        }, 10);
        
        // ESC para fechar
        const handleEsc = (e) => {
            if (e.key === 'Escape') {
                this.closeLightbox(modal);
                document.removeEventListener('keydown', handleEsc);
            }
        };
        document.addEventListener('keydown', handleEsc);
    }
    
    closeLightbox(modal) {
        modal.style.opacity = '0';
        setTimeout(() => {
            document.body.removeChild(modal);
        }, 300);
    }
    
    // Timers de eventos
    initTimers() {
        this.updateTimers();
        setInterval(() => this.updateTimers(), 1000);
    }
    
    updateTimers() {
        const now = new Date();
        document.querySelectorAll('.timer').forEach(el => {
            const dateStr = el.getAttribute('data-date');
            const eventDate = new Date(dateStr);
            const diff = eventDate - now;
            
            if (diff > 0) {
                const h = Math.floor(diff / 1000 / 60 / 60);
                const m = Math.floor((diff / 1000 / 60) % 60);
                const s = Math.floor((diff / 1000) % 60);
                el.textContent = `${h.toString().padStart(2,'0')}:${m.toString().padStart(2,'0')}:${s.toString().padStart(2,'0')}`;
            } else {
                el.textContent = 'Em andamento!';
                el.style.color = '#4cff7e';
            }
        });
    }
    
    // Carregar status do servidor via API
    async loadServerStatus() {
        try {
            const cachedData = this.apiCache.get('server-status');
            if (cachedData && Date.now() - cachedData.timestamp < this.cacheTimeout) {
                this.updateStatusDisplay(cachedData.data);
                return;
            }
            
            const response = await fetch('/api/?endpoint=status');
            if (!response.ok) throw new Error('Erro na API');
            
            const data = await response.json();
            
            // Cache dos dados
            this.apiCache.set('server-status', {
                data: data,
                timestamp: Date.now()
            });
            
            this.updateStatusDisplay(data);
        } catch (error) {
            console.warn('Erro ao carregar status:', error);
            // Sem dados reais: mostra "--" em vez de números inventados
            this.updateStatusDisplay({ unavailable: true });
        }
    }
    
    updateStatusDisplay(data) {
        const playersEl = document.querySelector('#players-online span');
        const accountsEl = document.querySelector('#total-accounts span');
        const statusEl = document.querySelector('.status-header');
        
        const heroStatus = document.getElementById('server-status');
        const dot = document.querySelector('.live-item .dot');
        
        if (data.unavailable) {
            if (playersEl) playersEl.textContent = '--';
            if (accountsEl) accountsEl.textContent = '--';
            if (heroStatus) heroStatus.textContent = 'Indisponível';
            if (dot) dot.style.background = '#94a3b8';
            if (statusEl) { statusEl.textContent = 'Status indisponível'; statusEl.style.color = '#94a3b8'; }
            return;
        }
        
        if (playersEl) playersEl.textContent = data.players_online || 0;
        if (accountsEl) accountsEl.textContent = data.total_accounts || 0;
        if (heroStatus) heroStatus.textContent = data.online ? 'Online' : 'Offline';
        if (dot) dot.style.background = data.online ? '#22c55e' : '#ef4444';
        
        if (statusEl) {
            statusEl.textContent = data.online ? 'Servidor Online' : 'Servidor Offline';
            statusEl.style.color = data.online ? '#4cff7e' : '#ff4f4f';
        }
    }
    
    // Copiar texto (PIX, etc.)
    static async copyToClipboard(text, successMessage = 'Copiado!') {
        try {
            await navigator.clipboard.writeText(text);
            this.showToast(successMessage);
        } catch (error) {
            // Fallback para browsers antigos
            const textArea = document.createElement('textarea');
            textArea.value = text;
            document.body.appendChild(textArea);
            textArea.select();
            document.execCommand('copy');
            document.body.removeChild(textArea);
            this.showToast(successMessage);
        }
    }
    
    // Toast notifications
    static showToast(message, type = 'success') {
        const toast = document.createElement('div');
        toast.className = `toast toast-${type}`;
        toast.textContent = message;
        toast.style.cssText = `
            position: fixed; top: 20px; right: 20px; z-index: 10000;
            background: ${type === 'success' ? '#4cff7e' : '#ff4f4f'};
            color: #000; padding: 12px 20px; border-radius: 8px;
            font-weight: bold; opacity: 0; transform: translateX(100%);
            transition: all 0.3s ease;
        `;
        
        document.body.appendChild(toast);
        
        setTimeout(() => {
            toast.style.opacity = '1';
            toast.style.transform = 'translateX(0)';
        }, 10);
        
        setTimeout(() => {
            toast.style.opacity = '0';
            toast.style.transform = 'translateX(100%)';
            setTimeout(() => document.body.removeChild(toast), 300);
        }, 3000);
    }
}

// Inicializar quando DOM carregar
document.addEventListener('DOMContentLoaded', () => {
    window.ragnaverse = new RagnaVerse();
});

// Função global para copiar PIX
window.copiarPix = function() {
    RagnaVerse.copyToClipboard('ragna.verse@pix.com', 'Chave PIX copiada!');
};

// ==========================================================================
// FUNÇÕES PARA PÁGINAS DE FORMULÁRIOS
// ==========================================================================

// Função para toggle de senha
function togglePassword() {
    const passwordInput = document.getElementById('password');
    const toggleBtn = document.querySelector('.password-toggle');
    
    if (passwordInput.type === 'password') {
        passwordInput.type = 'text';
        toggleBtn.textContent = '🙈';
    } else {
        passwordInput.type = 'password';
        toggleBtn.textContent = '👁️';
    }
}

// Função para simular download
function startDownload() {
    const btn = document.querySelector('.download-btn');
    const progress = document.querySelector('.download-progress');
    const progressFill = document.querySelector('.progress-fill');
    const progressText = document.querySelector('.progress-text');
    
    if (!progress) return;
    
    btn.style.display = 'none';
    progress.style.display = 'block';
    
    let percentage = 0;
    const interval = setInterval(() => {
        percentage += Math.random() * 10;
        if (percentage >= 100) {
            percentage = 100;
            clearInterval(interval);
            progressText.textContent = 'Download concluído! Verifique sua pasta de downloads.';
            setTimeout(() => {
                progress.style.display = 'none';
                btn.style.display = 'inline-flex';
                btn.textContent = '✅ Download Concluído';
            }, 2000);
        } else {
            progressText.textContent = `Baixando... ${Math.round(percentage)}%`;
        }
        progressFill.style.width = percentage + '%';
    }, 500);
}

// Validação de formulários
document.addEventListener('DOMContentLoaded', function() {
    const registerForm = document.getElementById('registerForm');
    const loginForm = document.getElementById('loginForm');
    
    // Validação do cadastro
    if (registerForm) {
        registerForm.addEventListener('submit', function(e) {
            e.preventDefault();
            
            const password = document.getElementById('password').value;
            const confirmPassword = document.getElementById('confirmPassword').value;
            const terms = document.getElementById('terms').checked;
            
            if (password !== confirmPassword) {
                showFormMessage('As senhas não coincidem!', 'error');
                return;
            }
            
            if (!terms) {
                showFormMessage('Você deve aceitar os termos de uso!', 'error');
                return;
            }
            
            showFormMessage('Cadastro realizado com sucesso! Redirecionando...', 'success');
            setTimeout(() => {
                window.location.href = 'login.html';
            }, 2000);
        });
    }
    
    // Validação do login
    if (loginForm) {
        loginForm.addEventListener('submit', function(e) {
            e.preventDefault();
            
            const username = document.getElementById('username').value;
            const password = document.getElementById('password').value;
            
            if (!username || !password) {
                showFormMessage('Preencha todos os campos!', 'error');
                return;
            }
            
            showFormMessage('Login realizado com sucesso! Redirecionando...', 'success');
            setTimeout(() => {
                window.location.href = 'index.html';
            }, 2000);
        });
    }
});

// Função para mostrar mensagens nos formulários
function showFormMessage(message, type = 'info') {
    const existingMessage = document.querySelector('.form-message');
    if (existingMessage) {
        existingMessage.remove();
    }
    
    const messageDiv = document.createElement('div');
    messageDiv.className = `form-message form-message-${type}`;
    messageDiv.textContent = message;
    
    const colors = {
        success: '#22c55e',
        error: '#ef4444',
        info: '#3b82f6'
    };
    
    messageDiv.style.cssText = `
        position: fixed;
        top: 20px;
        right: 20px;
        background: ${colors[type]};
        color: white;
        padding: 12px 20px;
        border-radius: 8px;
        z-index: 10000;
        font-size: 14px;
        box-shadow: 0 4px 12px rgba(0,0,0,0.3);
        transform: translateX(100%);
        transition: transform 0.3s ease;
    `;
    
    document.body.appendChild(messageDiv);
    
    setTimeout(() => messageDiv.style.transform = 'translateX(0)', 100);
    setTimeout(() => {
        messageDiv.style.transform = 'translateX(100%)';
        setTimeout(() => messageDiv.remove(), 300);
    }, 4000);
}

// Tornar funções globais
window.togglePassword = togglePassword;
window.startDownload = startDownload;
window.showFormMessage = showFormMessage;
