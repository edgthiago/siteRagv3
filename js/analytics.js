/**
 * RagnaVerse Simple Analytics
 * Sistema básico de tracking para FluxCP
 */

class RagnaAnalytics {
    constructor() {
        this.sessionId = this.generateSessionId();
        this.events = [];
        this.init();
    }
    
    init() {
        this.trackBasicEvents();
    }
    
    generateSessionId() {
        return Date.now().toString(36) + Math.random().toString(36).substr(2);
    }
    
    // Tracking básico e simples
    trackBasicEvents() {
        // Page views
        this.trackEvent('page_view', {
            url: window.location.href,
            timestamp: Date.now()
        });
        
        // Cliques importantes
        document.addEventListener('click', (e) => {
            if (e.target.matches('.btn, .hero-btn, .nav-link')) {
                this.trackEvent('click', {
                    element: e.target.textContent?.trim(),
                    url: e.target.href || window.location.href
                });
            }
        });
        
        // Enviar dados simples
        setTimeout(() => {
            this.sendEvents();
        }, 10000);
    }
    
    // Envio simplificado
    sendEvents() {
        if (this.events.length === 0) return;
        
        const payload = {
            session_id: this.sessionId,
            events: [...this.events]
        };
        
        this.events = [];
        
        fetch('/api/simple-analytics', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(payload)
        }).catch(() => {}); // Falha silenciosa
    }
    
    trackEvent(type, data = {}) {
        this.events.push({ type, data, timestamp: Date.now() });
    }
}

// Inicialização simples
document.addEventListener('DOMContentLoaded', () => {
    window.ragnaAnalytics = new RagnaAnalytics();
});

window.RagnaAnalytics = RagnaAnalytics;
