import os
from flask import Flask
from database.models import db
from dotenv import load_dotenv

load_dotenv()

def create_app(config_name='production'):
    app = Flask(__name__)
    
    # Configuration
    app.config['SQLALCHEMY_DATABASE_URI'] = os.getenv('DATABASE_URL', 'postgresql://localhost/catalyst_research')
    app.config['SQLALCHEMY_TRACK_MODIFICATIONS'] = False
    app.config['SECRET_KEY'] = os.getenv('SECRET_KEY', 'dev-key-123')

    db.init_app(app)

    @app.route('/health')
    def health():
        return {"status": "healthy", "service": "catalyst-research-api"}, 200

    # Registration of blueprints will happen here
    
    return app
