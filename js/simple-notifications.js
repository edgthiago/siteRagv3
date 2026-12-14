/**
 * Sistema Simples de Notificações para RagnaVerse
 * Apenas notificações locais básicas
 */

class SimpleNotifications {
    constructor() {
        this.init();
    }
    
    init() {
        this.createNotificationButton();
        this.setupEventListeners();
    }
    
    createNotificationButton() {
        const header = document.querySelector('.header') || document.querySelector('header');
        if (!header) return;
        
        const notifyBtn = document.createElement('div');
        notifyBtn.className = 'notification-simple';
        notifyBtn.innerHTML = `
            <button class="notify-btn glass" title="Ativar Notificações">
                🔔 <span>Notificações</span>
            </button>
        `;
        
        // Estilos simples
        const styles = document.createElement('style');
        styles.textContent = `
            .notification-simple {
                margin-left: auto;
            }
            .notify-btn {
                background: rgba(255, 79, 247, 0.2);
                border: 1px solid rgba(255, 79, 247, 0.4);
                color: white;
                padding: 8px 16px;
                border-radius: 8px;
                cursor: pointer;
                display: flex;
                align-items: center;
                gap: 6px;
                transition: all 0.3s ease;
            }
            .notify-btn:hover {
                background: rgba(255, 79, 247, 0.3);
                transform: translateY(-2px);
            }
            .notify-btn.active {
                background: rgba(34, 197, 94, 0.3);
                border-color: rgba(34, 197, 94, 0.5);
            }
        `;
        document.head.appendChild(styles);
        header.appendChild(notifyBtn);
    }
    
    setupEventListeners() {
        document.addEventListener('click', (e) => {
            if (e.target.closest('.notify-btn')) {
                this.toggleNotifications();
            }
        });
    }
    
    async toggleNotifications() {
        const btn = document.querySelector('.notify-btn');
        
        if (Notification.permission === 'granted') {
            localStorage.removeItem('notifications-enabled');
            btn.classList.remove('active');
            btn.innerHTML = '🔔 <span>Notificações</span>';
            this.showToast('Notificações desativadas', 'info');
        } else {
            const permission = await Notification.requestPermission();
            if (permission === 'granted') {
                localStorage.setItem('notifications-enabled', 'true');
                btn.classList.add('active');
                btn.innerHTML = '🔔 <span>Ativas</span>';
                this.showToast('Notificações ativadas!', 'success');
                this.sendTestNotification();
            } else {
                this.showToast('Permissão negada', 'error');
            }
        }
    }
    
    sendTestNotification() {
        if (Notification.permission === 'granted') {
            new Notification('RagnaVerse', {
                body: 'Notificações ativadas com sucesso!',
                icon: '/assets/icon-192.png?v=2'
            });
        }
    }
    
    showToast(message, type = 'info') {
        const toast = document.createElement('div');
        toast.className = `toast toast-${type}`;
        toast.textContent = message;
        
        const colors = {
            success: '#22c55e',
            error: '#ef4444',
            info: '#3b82f6'
        };
        
        toast.style.cssText = `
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
        
        document.body.appendChild(toast);
        
        setTimeout(() => toast.style.transform = 'translateX(0)', 100);
        setTimeout(() => {
            toast.style.transform = 'translateX(100%)';
            setTimeout(() => document.body.removeChild(toast), 300);
        }, 3000);
    }
}

// Inicializar quando DOM carregar
document.addEventListener('DOMContentLoaded', () => {
    window.simpleNotifications = new SimpleNotifications();
});
