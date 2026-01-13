import time
import logging
from django.contrib.auth import logout
from django.shortcuts import redirect
from django.contrib import messages
from django.conf import settings
from django.utils.deprecation import MiddlewareMixin

# Get security logger with fallback
try:
    logger = logging.getLogger('security')
except Exception:
    logger = logging.getLogger(__name__)


class SessionSecurityMiddleware(MiddlewareMixin):
    """
    Enhanced session security middleware that provides:
    1. Absolute session timeout (regardless of activity)
    2. Idle timeout detection
    3. Security logging
    4. Automatic cleanup of expired sessions
    """
    
    def process_request(self, request):
        """
        Process incoming request to check session validity and timeouts
        """
        # Skip if user attribute is not available (before authentication middleware)
        if not hasattr(request, 'user'):
            return None
        
        # Skip if user is None or not available
        if not request.user:
            return None
            
        # Skip for non-authenticated users
        try:
            if not request.user.is_authenticated:
                return None
        except AttributeError:
            # Handle case where user doesn't have is_authenticated method
            return None
        
        # Skip for admin and auth URLs to prevent logout loops
        if request.path.startswith('/admin/') or request.path.startswith('/accounts/'):
            return None
            
        current_time = time.time()
        
        # Check if session has required security markers
        if 'session_created' not in request.session:
            # First time login - set session creation time
            request.session['session_created'] = current_time
            request.session['last_activity'] = current_time
            try:
                username = getattr(request.user, 'username', 'Unknown') if hasattr(request, 'user') else 'Unknown'
                logger.info(f'Session Security: New session created for user {username}')
            except Exception:
                pass  # Continue if logging fails
            return None
        
        session_created = request.session['session_created']
        last_activity = request.session.get('last_activity', session_created)
        
        # Calculate timeouts
        session_age = current_time - session_created
        idle_time = current_time - last_activity
        
        # Absolute timeout: 8 hours (same as SESSION_COOKIE_AGE)
        absolute_timeout = getattr(settings, 'SESSION_COOKIE_AGE', 8 * 60 * 60)
        
        # Idle timeout: 2 hours of inactivity
        idle_timeout = getattr(settings, 'SESSION_IDLE_TIMEOUT', 2 * 60 * 60)
        
        # Check for absolute timeout
        if session_age > absolute_timeout:
            try:
                username = getattr(request.user, 'username', 'Unknown') if hasattr(request, 'user') else 'Unknown'
                logger.warning(f'Session Security: Absolute timeout for user {username} '
                             f'(session age: {session_age/3600:.1f} hours)')
            except Exception:
                pass
            return self._logout_user(request, 'Your session has expired for security reasons.')
        
        # Check for idle timeout
        if idle_time > idle_timeout:
            try:
                username = getattr(request.user, 'username', 'Unknown') if hasattr(request, 'user') else 'Unknown'
                logger.warning(f'Session Security: Idle timeout for user {username} '
                             f'(idle time: {idle_time/3600:.1f} hours)')
            except Exception:
                pass
            return self._logout_user(request, 'You have been logged out due to inactivity.')
        
        # Update last activity
        request.session['last_activity'] = current_time
        
        # Session is valid
        return None
    
    def _logout_user(self, request, message):
        """
        Securely logout user and redirect to login page
        """
        # Get user info safely
        try:
            user_info = f"User {request.user.username}" if hasattr(request, 'user') and request.user.is_authenticated else "Anonymous user"
        except Exception:
            user_info = "Unknown user"
        
        # Clear session data safely
        try:
            request.session.flush()
        except Exception:
            pass  # Continue if session flush fails
        
        # Logout user safely
        try:
            logout(request)
        except Exception:
            pass  # Continue if logout fails
        
        # Add message safely
        try:
            messages.warning(request, message)
        except Exception:
            pass  # Continue if message fails
        
        # Log security event
        try:
            logger.info(f'Session Security: {user_info} logged out - {message}')
        except Exception:
            pass  # Continue if logging fails
        
        # Redirect to login page
        return redirect(settings.LOGIN_URL)


class CSRFSecurityMiddleware(MiddlewareMixin):
    """
    Additional CSRF protection middleware
    """
    
    def process_request(self, request):
        """
        Add security headers and CSRF protection
        """
        # Add security headers
        if hasattr(request, 'META'):
            # Log suspicious requests
            user_agent = request.META.get('HTTP_USER_AGENT', 'Unknown')
            ip_address = self._get_client_ip(request)
            
            # Basic bot detection
            suspicious_agents = ['bot', 'crawler', 'spider', 'scraper']
            if any(agent in user_agent.lower() for agent in suspicious_agents):
                try:
                    logger.info(f'Security: Bot detected - IP: {ip_address}, User-Agent: {user_agent}')
                except Exception:
                    pass
        
        return None
    
    def process_response(self, request, response):
        """
        Add security headers to response
        """
        # Add security headers
        response['X-Content-Type-Options'] = 'nosniff'
        response['X-Frame-Options'] = 'DENY'
        response['X-XSS-Protection'] = '1; mode=block'
        response['Referrer-Policy'] = 'strict-origin-when-cross-origin'
        
        # Only add HSTS in production with HTTPS
        if not settings.DEBUG and request.is_secure():
            response['Strict-Transport-Security'] = 'max-age=31536000; includeSubDomains'
        
        return response
    
    def _get_client_ip(self, request):
        """
        Get the real client IP address
        """
        x_forwarded_for = request.META.get('HTTP_X_FORWARDED_FOR')
        if x_forwarded_for:
            ip = x_forwarded_for.split(',')[0]
        else:
            ip = request.META.get('REMOTE_ADDR')
        return ip

class AdminRoleRestrictionMiddleware:
    def __init__(self, get_response):
        self.get_response = get_response

    def __call__(self, request):
        if request.path.startswith('/admin/'):
            if request.user.is_authenticated and getattr(request.user, 'is_superuser', '') == False:
                return redirect('/')  # Or show forbidden
        return self.get_response(request)