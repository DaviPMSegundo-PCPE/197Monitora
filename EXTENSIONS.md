"""
Exemplo de extensões e integrações futuras
"""

# ===== SMS Integration Example =====
class SMSNotificationService:
    """Serviço de notificação por SMS (Twilio, AWS SNS, etc)"""
    
    def __init__(self, provider: str = 'twilio', api_key: str = None):
        """
        Inicializa o serviço de SMS
        
        Args:
            provider: Provedor de SMS (twilio, aws_sns)
            api_key: Chave da API
        """
        self.provider = provider
        self.api_key = api_key
    
    def send_location_sms(self, phone_number: str, latitude: float, longitude: float):
        """
        Envia localização via SMS
        
        Args:
            phone_number: Número de telefone
            latitude: Latitude
            longitude: Longitude
        """
        # Implementar conforme provedor escolhido
        pass


# ===== Email Notification Example =====
class EmailNotificationService:
    """Serviço de notificação por email"""
    
    def __init__(self, smtp_server: str, smtp_port: int, username: str, password: str):
        """
        Inicializa o serviço de email
        
        Args:
            smtp_server: Servidor SMTP
            smtp_port: Porta SMTP
            username: Usuário
            password: Senha
        """
        self.smtp_server = smtp_server
        self.smtp_port = smtp_port
        self.username = username
        self.password = password
    
    def send_location_email(self, recipient: str, latitude: float, longitude: float):
        """
        Envia localização via email
        
        Args:
            recipient: Email do destinatário
            latitude: Latitude
            longitude: Longitude
        """
        # Implementar envio de email
        pass


# ===== Map Integration Example =====
class MapService:
    """Integração com serviços de mapa (Google Maps, OpenStreetMap)"""
    
    def __init__(self, api_key: str = None, provider: str = 'google_maps'):
        """
        Inicializa o serviço de mapa
        
        Args:
            api_key: Chave da API
            provider: Provedor (google_maps, openstreetmap)
        """
        self.api_key = api_key
        self.provider = provider
    
    def get_address_from_coordinates(self, latitude: float, longitude: float) -> str:
        """
        Converte coordenadas em endereço (Reverse Geocoding)
        
        Args:
            latitude: Latitude
            longitude: Longitude
            
        Returns:
            Endereço em texto
        """
        # Implementar reverse geocoding
        pass
    
    def generate_map_url(self, latitude: float, longitude: float, zoom: int = 15) -> str:
        """
        Gera URL de mapa para compartilhamento
        
        Args:
            latitude: Latitude
            longitude: Longitude
            zoom: Nível de zoom
            
        Returns:
            URL do mapa
        """
        # Gerar URL do mapa
        pass


# ===== Web Dashboard Example =====
class WebDashboard:
    """Dashboard web para visualização de localizações"""
    
    def __init__(self, port: int = 5000):
        """
        Inicializa o dashboard web
        
        Args:
            port: Porta do servidor web
        """
        self.port = port
    
    def render_location_map(self, user_id: int):
        """
        Renderiza mapa com localização do usuário
        
        Args:
            user_id: ID do usuário
        """
        # Implementar com Flask/Django
        pass
    
    def render_location_history(self, user_id: int):
        """
        Renderiza histórico de localizações
        
        Args:
            user_id: ID do usuário
        """
        # Implementar gráficos e tabelas
        pass


# ===== Geofencing Example =====
class GeofenceService:
    """Serviço de geofencing (alertas de área)"""
    
    def __init__(self):
        """Inicializa o serviço de geofencing"""
        self.geofences = []
    
    def create_geofence(self, latitude: float, longitude: float, radius: float, name: str):
        """
        Cria uma cerca geográfica
        
        Args:
            latitude: Latitude do centro
            longitude: Longitude do centro
            radius: Raio em metros
            name: Nome da cerca
        """
        # Salvar geofence
        pass
    
    def check_location_in_geofence(self, latitude: float, longitude: float, geofence_id: int) -> bool:
        """
        Verifica se localização está dentro de um geofence
        
        Args:
            latitude: Latitude
            longitude: Longitude
            geofence_id: ID do geofence
            
        Returns:
            True se dentro do geofence
        """
        # Implementar verificação
        pass


# ===== Push Notification Example =====
class PushNotificationService:
    """Serviço de notificações push (Firebase, OneSignal)"""
    
    def __init__(self, provider: str = 'firebase', api_key: str = None):
        """
        Inicializa o serviço de push notifications
        
        Args:
            provider: Provedor (firebase, onesignal)
            api_key: Chave da API
        """
        self.provider = provider
        self.api_key = api_key
    
    def send_push_notification(self, user_id: int, title: str, message: str):
        """
        Envia notificação push
        
        Args:
            user_id: ID do usuário
            title: Título da notificação
            message: Mensagem
        """
        # Implementar envio de push
        pass


# ===== Usage Example =====
if __name__ == "__main__":
    # Exemplo de como estender a aplicação
    
    # Adicionar notificação por SMS
    # sms_service = SMSNotificationService(provider='twilio', api_key='sua_chave')
    # sms_service.send_location_sms('+5511999999999', -23.5505, -46.6333)
    
    # Adicionar integração com mapas
    # map_service = MapService(api_key='sua_chave_google_maps')
    # endereco = map_service.get_address_from_coordinates(-23.5505, -46.6333)
    # url_mapa = map_service.generate_map_url(-23.5505, -46.6333)
    
    # Adicionar geofencing
    # geofence = GeofenceService()
    # geofence.create_geofence(-23.5505, -46.6333, 500, "Empresa")
    # dentro = geofence.check_location_in_geofence(-23.5510, -46.6340, geofence_id=1)
    
    pass
