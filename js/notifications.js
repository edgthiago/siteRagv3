/**
 * RagnaVerse Push Notification Manager
 * Sistema completo de notificações push para eventos do servidor
 */

class PushNotificationManager {
    constructor() {
        this.registration = null;
        this.permission = Notification.permission;
        this.isSupported = 'serviceWorker' in navigator && 'PushManager' in window;
        this.vapidPublicKey = 'BMxYAjO8Q8mw8Ej9TCHaP-3J6GpnJPZy_2X4vV8R3qYK1NzQ9mB4X7V6R3qY_2X4vV8R3qYK1NzQ9mB4X7V6R3qY'; // Substitua pela sua chave VAPID real
        
        this.init();
    }
    
    async init() {
        if (!this.isSupported) {
            console.warn('Push notifications not supported');
            return;
        }
        
        try {
            // Registrar service worker
            this.registration = await navigator.serviceWorker.register('/sw.js');
            console.log('Service Worker registered for push notifications');
            
            // Configurar interface de usuário
            this.setupUI();
            
            // Verificar estado da permissão
            this.updatePermissionState();
            
        } catch (error) {
            console.error('Failed to register service worker:', error);
        }
    }
    
    setupUI() {
        // Criar botão de notificações se não existir
        if (!document.querySelector('.notification-toggle')) {
            this.createNotificationToggle();
        }
        
        // Event listeners
        document.addEventListener('click', (e) => {
            if (e.target.matches('.notification-enable')) {
                this.requestPermission();
            } else if (e.target.matches('.notification-disable')) {
                this.disableNotifications();
            } else if (e.target.matches('.notification-settings')) {
                this.openSettings();
            }
        });
    }
    
    createNotificationToggle() {
        const header = document.querySelector('.header') || document.querySelector('header');
        if (!header) return;
        
        const notificationToggle = document.createElement('div');
        notificationToggle.className = 'notification-toggle';
        notificationToggle.innerHTML = `
            <div class="notification-widget glass">
                <i class="notification-icon">🔔</i>
                <span class="notification-status">Ativar Notificações</span>
                <div class="notification-dropdown" style="display: none;">
                    <div class="notification-option" data-type="events">
                        <span>Eventos do Servidor</span>
                        <input type="checkbox" id="notify-events" />
                    </div>
                    <div class="notification-option" data-type="maintenance">
                        <span>Manutenções</span>
                        <input type="checkbox" id="notify-maintenance" />
                    </div>
                    <div class="notification-option" data-type="updates">
                        <span>Atualizações</span>
                        <input type="checkbox" id="notify-updates" />
                    </div>
                    <div class="notification-actions">
                        <button class="btn btn-small notification-enable">Ativar</button>
                        <button class="btn btn-small notification-disable" style="display: none;">Desativar</button>
                    </div>
                </div>
            </div>
        `;
        
        // Adicionar estilos
        this.addNotificationStyles();
        
        // Inserir no header
        header.appendChild(notificationToggle);
        
        // Toggle dropdown
        notificationToggle.addEventListener('click', (e) => {
            if (!e.target.matches('button')) {
                const dropdown = notificationToggle.querySelector('.notification-dropdown');
                dropdown.style.display = dropdown.style.display === 'none' ? 'block' : 'none';
            }
        });
    }
    
    addNotificationStyles() {
        if (document.querySelector('#notification-styles')) return;
        
        const styles = document.createElement('style');
        styles.id = 'notification-styles';
        styles.textContent = `
            .notification-widget {
                position: relative;
                cursor: pointer;
                padding: 10px 15px;
                border-radius: 8px;
                display: flex;
                align-items: center;
                gap: 8px;
                background: rgba(255, 255, 255, 0.1);
                backdrop-filter: blur(10px);
                border: 1px solid rgba(255, 255, 255, 0.2);
                transition: all 0.3s ease;
            }
            
            .notification-widget:hover {
                background: rgba(255, 255, 255, 0.15);
                transform: translateY(-2px);
            }
            
            .notification-icon {
                font-size: 18px;
                filter: drop-shadow(0 0 8px rgba(255, 215, 0, 0.8));
            }
            
            .notification-status {
                color: white;
                font-size: 14px;
                font-weight: 500;
            }
            
            .notification-dropdown {
                position: absolute;
                top: 100%;
                right: 0;
                background: rgba(15, 23, 42, 0.95);
                backdrop-filter: blur(20px);
                border: 1px solid rgba(255, 255, 255, 0.1);
                border-radius: 12px;
                padding: 15px;
                min-width: 250px;
                z-index: 1000;
                box-shadow: 0 10px 30px rgba(0, 0, 0, 0.5);
            }
            
            .notification-option {
                display: flex;
                justify-content: space-between;
                align-items: center;
                padding: 8px 0;
                color: white;
                border-bottom: 1px solid rgba(255, 255, 255, 0.1);
            }
            
            .notification-option:last-of-type {
                border-bottom: none;
            }
            
            .notification-actions {
                margin-top: 15px;
                display: flex;
                gap: 10px;
            }
            
            .notification-actions .btn {
                flex: 1;
                padding: 8px 12px;
                font-size: 12px;
            }
            
            .notification-enabled {
                color: #22c55e !important;
            }
            
            .notification-disabled {
                color: #ef4444 !important;
            }
        `;
        
        document.head.appendChild(styles);
    }
    
    async requestPermission() {
        try {
            const permission = await Notification.requestPermission();
            
            if (permission === 'granted') {
                await this.subscribe();
                this.updatePermissionState();
                this.showSuccessMessage('Notificações ativadas com sucesso!');
            } else {
                this.showErrorMessage('Permissão para notificações negada');
            }
        } catch (error) {
            console.error('Error requesting notification permission:', error);
            this.showErrorMessage('Erro ao ativar notificações');
        }
    }
    
    async subscribe() {
        try {
            // Converter VAPID key
            const applicationServerKey = this.urlBase64ToUint8Array(this.vapidPublicKey);
            
            // Criar subscription
            const subscription = await this.registration.pushManager.subscribe({
                userVisibleOnly: true,
                applicationServerKey: applicationServerKey
            });
            
            // Enviar subscription para o servidor
            await this.sendSubscriptionToServer(subscription);
            
            // Salvar localmente
            this.saveSubscription(subscription);
            
            return subscription;
        } catch (error) {
            console.error('Failed to subscribe to push notifications:', error);
            throw error;
        }
    }
    
    async sendSubscriptionToServer(subscription) {
        try {
            const response = await fetch('/api/notifications/subscribe', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json'
                },
                body: JSON.stringify({
                    subscription: subscription,
                    preferences: this.getNotificationPreferences()
                })
            });
            
            if (!response.ok) {
                throw new Error('Failed to save subscription on server');
            }
        } catch (error) {
            console.error('Error sending subscription to server:', error);
            throw error;
        }
    }
    
    getNotificationPreferences() {
        return {
            events: document.querySelector('#notify-events')?.checked || true,
            maintenance: document.querySelector('#notify-maintenance')?.checked || true,
            updates: document.querySelector('#notify-updates')?.checked || true
        };
    }
    
    saveSubscription(subscription) {
        localStorage.setItem('push-subscription', JSON.stringify(subscription));
        localStorage.setItem('notification-preferences', JSON.stringify(this.getNotificationPreferences()));
    }
    
    async disableNotifications() {
        try {
            const subscription = await this.registration.pushManager.getSubscription();
            
            if (subscription) {
                await subscription.unsubscribe();
                await this.removeSubscriptionFromServer(subscription);
            }
            
            localStorage.removeItem('push-subscription');
            this.updatePermissionState();
            this.showSuccessMessage('Notificações desativadas');
        } catch (error) {
            console.error('Error disabling notifications:', error);
            this.showErrorMessage('Erro ao desativar notificações');
        }
    }
    
    async removeSubscriptionFromServer(subscription) {
        try {
            await fetch('/api/notifications/unsubscribe', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json'
                },
                body: JSON.stringify({ subscription })
            });
        } catch (error) {
            console.error('Error removing subscription from server:', error);
        }
    }
    
    updatePermissionState() {
        const widget = document.querySelector('.notification-widget');
        const status = document.querySelector('.notification-status');
        const enableBtn = document.querySelector('.notification-enable');
        const disableBtn = document.querySelector('.notification-disable');
        
        if (!widget) return;
        
        if (Notification.permission === 'granted' && localStorage.getItem('push-subscription')) {
            status.textContent = 'Notificações Ativas';
            status.className = 'notification-status notification-enabled';
            enableBtn.style.display = 'none';
            disableBtn.style.display = 'block';
        } else {
            status.textContent = 'Ativar Notificações';
            status.className = 'notification-status';
            enableBtn.style.display = 'block';
            disableBtn.style.display = 'none';
        }
    }
    
    // Utility functions
    urlBase64ToUint8Array(base64String) {
        const padding = '='.repeat((4 - base64String.length % 4) % 4);
        const base64 = (base64String + padding)
            .replace(/-/g, '+')
            .replace(/_/g, '/');
        
        const rawData = window.atob(base64);
        const outputArray = new Uint8Array(rawData.length);
        
        for (let i = 0; i < rawData.length; ++i) {
            outputArray[i] = rawData.charCodeAt(i);
        }
        return outputArray;
    }
    
    showSuccessMessage(message) {
        this.showToast(message, 'success');
    }
    
    showErrorMessage(message) {
        this.showToast(message, 'error');
    }
    
    showToast(message, type = 'info') {
        const toast = document.createElement('div');
        toast.className = `toast toast-${type}`;
        toast.textContent = message;
        
        // Estilos do toast
        toast.style.cssText = `
            position: fixed;
            top: 20px;
            right: 20px;
            background: ${type === 'success' ? '#22c55e' : type === 'error' ? '#ef4444' : '#3b82f6'};
            color: white;
            padding: 15px 20px;
            border-radius: 8px;
            z-index: 10000;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.3);
            transform: translateX(100%);
            transition: transform 0.3s ease;
            max-width: 300px;
        `;
        
        document.body.appendChild(toast);
        
        // Animar entrada
        setTimeout(() => {
            toast.style.transform = 'translateX(0)';
        }, 100);
        
        // Remover após 5 segundos
        setTimeout(() => {
            toast.style.transform = 'translateX(100%)';
            setTimeout(() => {
                document.body.removeChild(toast);
            }, 300);
        }, 5000);
    }
    
    // API pública para envio de notificações locais
    async sendLocalNotification(title, options = {}) {
        if (Notification.permission !== 'granted') {
            return false;
        }
        
        const notification = new Notification(title, {
            icon: '/assets/icon-192.png',
            badge: '/assets/icon-192.png',
            tag: 'ragnaverse',
            requireInteraction: false,
            ...options
        });
        
        // Auto-close após 5 segundos
        setTimeout(() => {
            notification.close();
        }, 5000);
        
        return notification;
    }
    
    // Integração com eventos do servidor
    setupServerEventNotifications() {
        // Verificar eventos programados
        this.checkScheduledEvents();
        
        // Polling para novos eventos
        setInterval(() => {
            this.checkScheduledEvents();
        }, 300000); // 5 minutos
    }
    
    async checkScheduledEvents() {
        try {
            const response = await fetch('/api/events/upcoming');
            const events = await response.json();
            
            events.forEach(event => {
                const eventTime = new Date(event.start_time);
                const now = new Date();
                const timeDiff = eventTime - now;
                
                // Notificar 15 minutos antes
                if (timeDiff > 0 && timeDiff <= 900000) {
                    this.sendLocalNotification(
                        `Evento em 15 minutos!`,
                        {
                            body: `${event.title} começará em breve`,
                            tag: `event-${event.id}`,
                            data: { eventId: event.id }
                        }
                    );
                }
            });
        } catch (error) {
            console.error('Error checking scheduled events:', error);
        }
    }
}

// Inicializar sistema de notificações
document.addEventListener('DOMContentLoaded', () => {
    window.pushManager = new PushNotificationManager();
    
    // Configurar notificações de eventos do servidor
    if (window.pushManager.isSupported) {
        window.pushManager.setupServerEventNotifications();
    }
});

// Exportar para uso global
window.PushNotificationManager = PushNotificationManager;
