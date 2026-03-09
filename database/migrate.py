import sys
import os

# Add parent directory to path to allow imports
sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), '..')))

from app import create_app
from database.models import db, CatalystComposition, PGMPrice

def run_migration():
    app = create_app('production')
    with app.app_context():
        print("Creating database tables...")
        db.create_all()
        print("✅ Database tables created successfully.")
        
        # Check if we need to seed initial data
        if PGMPrice.query.count() == 0:
            print("Seeding initial PGM prices...")
            metals = [
                PGMPrice(metal='Pt', price_usd_per_oz=950.0),
                PGMPrice(metal='Pd', price_usd_per_oz=1050.0),
                PGMPrice(metal='Rh', price_usd_per_oz=4500.0),
                PGMPrice(metal='Ir', price_usd_per_oz=5000.0),
                PGMPrice(metal='Ru', price_usd_per_oz=450.0)
            ]
            db.session.add_all(metals)
            db.session.commit()
            print("✅ Initial data seeded.")

if __name__ == '__main__':
    run_migration()
