import hashlib
import hmac
from   .config import PSEUDO_SALT

def pseudonymiser(identifiant: str, sel: str = PSEUDO_SALT) -> str:
    """HMAC-SHA256 tronqué : irréversible sans le sel (RGPD art. 4.5 et 25)."""
    mac = hmac.new(sel.encode(), identifiant.strip().lower().encode(), hashlib.sha256)
    return mac.hexdigest()[:32]