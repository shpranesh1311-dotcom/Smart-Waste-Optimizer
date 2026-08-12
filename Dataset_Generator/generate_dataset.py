"""
AI-Based Smart Waste Collection Optimizer Using Machine Learning in R.
Dataset Generator Script.

This script generates a realistic synthetic dataset for waste collection optimization.
Required libraries: pandas, numpy, random, datetime, faker

# If faker is not installed, install it using:
# pip install faker
"""

import os
import random
import datetime
import pandas as pd
import numpy as np
from faker import Faker

def get_season(month):
    """Return the season based on the month."""
    if month in ['December', 'January', 'February']:
        return 'Winter'
    elif month in ['March', 'April', 'May']:
        return 'Summer'
    elif month in ['June', 'July', 'August', 'September']:
        return 'Monsoon'
    else:
        return 'Post-Monsoon'

def generate_waste_dataset():
    # 17. Set random seed for reproducibility
    random.seed(42)
    np.random.seed(42)
    Faker.seed(42)
    
    fake = Faker()
    
    # 5. Use these areas
    areas_info = [
        {"Area_ID": "A001", "Area_Name": "Gandhipuram Commercial", "Area_Type": "Commercial"},
        {"Area_ID": "A002", "Area_Name": "Peelamedu Mixed", "Area_Type": "Mixed"},
        {"Area_ID": "A003", "Area_Name": "Singanallur Residential", "Area_Type": "Residential"},
        {"Area_ID": "A004", "Area_Name": "Saibaba Colony Residential", "Area_Type": "Residential"},
        {"Area_ID": "A005", "Area_Name": "RS Puram Commercial", "Area_Type": "Commercial"},
        {"Area_ID": "A006", "Area_Name": "Saravanampatti IT Hub", "Area_Type": "IT Hub"},
        {"Area_ID": "A007", "Area_Name": "Vadavalli Residential", "Area_Type": "Residential"},
        {"Area_ID": "A008", "Area_Name": "Kuniyamuthur Residential", "Area_Type": "Residential"},
        {"Area_ID": "A009", "Area_Name": "Podanur Industrial", "Area_Type": "Industrial"},
        {"Area_ID": "A010", "Area_Name": "Ukkadam Commercial", "Area_Type": "Commercial"}
    ]
    
    # Pre-define realistic stats for each area based on its type
    area_stats = {}
    for a in areas_info:
        atype = a["Area_Type"]
        if atype == 'Commercial':
            stats = {
                "Population": random.randint(30000, 50000), 
                "Res_Houses": random.randint(2000, 4000), 
                "Comm_Shops": random.randint(500, 1000), 
                "Restaurants": random.randint(80, 150), 
                "Markets": random.randint(2, 5), 
                "Schools": random.randint(2, 5), 
                "Hospitals": random.randint(2, 6)
            }
        elif atype == 'Residential':
            stats = {
                "Population": random.randint(40000, 70000), 
                "Res_Houses": random.randint(8000, 15000), 
                "Comm_Shops": random.randint(100, 250), 
                "Restaurants": random.randint(20, 50), 
                "Markets": random.randint(0, 2), 
                "Schools": random.randint(5, 12), 
                "Hospitals": random.randint(1, 4)
            }
        elif atype == 'Mixed':
            stats = {
                "Population": random.randint(45000, 60000), 
                "Res_Houses": random.randint(5000, 9000), 
                "Comm_Shops": random.randint(300, 600), 
                "Restaurants": random.randint(40, 90), 
                "Markets": random.randint(1, 3), 
                "Schools": random.randint(4, 8), 
                "Hospitals": random.randint(2, 5)
            }
        elif atype == 'IT Hub':
            stats = {
                "Population": random.randint(50000, 80000), 
                "Res_Houses": random.randint(4000, 8000), 
                "Comm_Shops": random.randint(200, 400), 
                "Restaurants": random.randint(60, 120), 
                "Markets": random.randint(1, 2), 
                "Schools": random.randint(3, 7), 
                "Hospitals": random.randint(2, 5)
            }
        elif atype == 'Industrial':
            stats = {
                "Population": random.randint(20000, 35000), 
                "Res_Houses": random.randint(3000, 6000), 
                "Comm_Shops": random.randint(50, 150), 
                "Restaurants": random.randint(10, 30), 
                "Markets": random.randint(0, 1), 
                "Schools": random.randint(1, 4), 
                "Hospitals": random.randint(1, 3)
            }
        area_stats[a["Area_ID"]] = stats
        
    # Generate a start date using faker
    start_date = fake.date_time_between(start_date='-2y', end_date='-1y')
    start_date = start_date.replace(hour=0, minute=0, second=0, microsecond=0)
    
    data_rows = []
    # 100 days across 10 areas = exactly 1000 records (approx 90 consecutive days)
    days_to_generate = 100 
    
    # Keep track of the last collection day per area to simulate realistic conditions
    collection_last_day_tracker = {a["Area_ID"]: random.randint(0, 2) for a in areas_info}
    
    for day in range(days_to_generate):
        current_date = start_date + datetime.timedelta(days=day)
        date_str = current_date.strftime('%Y-%m-%d')
        day_of_week = current_date.strftime('%A')
        month = current_date.strftime('%B')
        season = get_season(month)
        
        # Determine Weather based on season
        temp_base = 28.0 if season == 'Winter' else (35.0 if season == 'Summer' else 30.0)
        temperature = round(random.gauss(temp_base, 3.0), 1)
        
        humidity_base = 60.0 if season == 'Winter' else (50.0 if season == 'Summer' else 80.0)
        humidity = round(random.gauss(humidity_base, 10.0), 1)
        humidity = max(20.0, min(100.0, humidity))
        
        is_raining = (season == 'Monsoon' and random.random() < 0.6) or (random.random() < 0.1)
        rainfall = round(random.uniform(5.0, 50.0), 1) if is_raining else 0.0
        
        # Events (Holidays, Festivals, Special Events)
        is_weekend = day_of_week in ['Saturday', 'Sunday']
        holiday = 'Yes' if (is_weekend or random.random() < 0.05) else 'No'
        festival = 'Yes' if random.random() < 0.03 else 'No'
        special_event = 'Yes' if random.random() < 0.02 else 'No'
        
        for area in areas_info:
            a_id = area["Area_ID"]
            a_name = area["Area_Name"]
            a_type = area["Area_Type"]
            stats = area_stats[a_id]
            
            # Tourist Footfall Relationship: Rainfall reduces tourist footfall
            tourist_base = random.randint(100, 1000) if a_type in ['Commercial', 'Mixed'] else random.randint(0, 200)
            if rainfall > 10.0:
                tourist_base = int(tourist_base * 0.4)
            tourist_footfall = tourist_base
            
            # Waste Type Probability based on Area Type
            if a_type == 'Residential':
                waste_type = random.choice(['Organic', 'Organic', 'Organic', 'Mixed', 'Recyclable'])
            elif a_type == 'Commercial':
                waste_type = random.choice(['Mixed', 'Mixed', 'Organic', 'Recyclable', 'Recyclable'])
            elif a_type == 'Industrial':
                waste_type = random.choice(['Mixed', 'Mixed', 'Hazardous', 'Recyclable'])
            else:
                waste_type = random.choice(['Mixed', 'Organic', 'Recyclable'])
            
            # 7. Realistic Relationships for Base Waste Calculation
            base_waste = (stats['Population'] * 0.04 + 
                          stats['Comm_Shops'] * 3.5 + 
                          stats['Restaurants'] * 8.0 + 
                          stats['Markets'] * 40.0)
            
            # Area & Waste Type logic
            if a_type == 'Residential' and waste_type == 'Organic':
                base_waste *= 1.2
            if a_type == 'Commercial' and waste_type == 'Mixed':
                base_waste *= 1.2
            if waste_type == 'Organic':
                base_waste += stats['Restaurants'] * 10
            if waste_type == 'Mixed':
                base_waste += stats['Markets'] * 20
                
            # Date/Event modifiers
            if festival == 'Yes':
                base_waste *= random.uniform(1.15, 1.40) # Festivals increase waste by 15-40%
            if holiday == 'Yes' and a_type == 'Residential':
                base_waste *= random.uniform(1.10, 1.30) # Holidays increase residential waste
            if special_event == 'Yes':
                base_waste *= random.uniform(1.30, 1.60) # Special events significantly increase waste
            if rainfall > 20.0:
                base_waste *= random.uniform(0.85, 0.95) # Heavy rainfall slightly decreases waste
            if temperature > 32.0 and waste_type == 'Organic':
                base_waste *= random.uniform(1.05, 1.15) # Higher temperatures slightly increase organic waste
            if a_type == 'IT Hub' and not is_weekend:
                base_waste *= random.uniform(1.15, 1.30) # IT Hub produces more weekday waste
            if a_type == 'Industrial' and waste_type == 'Mixed':
                base_waste *= 1.1 # Industrial areas produce moderate mixed waste
                
            # Tourist footfall increases waste generation
            base_waste += tourist_footfall * 1.5
            
            # Add realistic randomness to final generated waste
            waste_generated = round(base_waste * random.uniform(0.9, 1.1), 2)
            
            # 8. Bin capacity must always be 8000 kg
            bin_capacity = 8000
            
            # 9. Calculate Bin_Fill_Level_Percentage with realistic variation
            fill_level_calculated = (waste_generated / bin_capacity) * 100
            variation = random.uniform(-2.0, 5.0)
            bin_fill_level = round(fill_level_calculated + variation, 2)
            bin_fill_level = max(0.0, bin_fill_level) # Ensure it doesn't go below 0
            bin_fill_level = min(bin_fill_level, 100.0) # Ensure it doesn't go above 100
            
            # Retrieve collection last day
            last_day = collection_last_day_tracker[a_id]
            
            # 10. Collection Required Conditions
            col_req = 'No'
            if bin_fill_level > 80:
                col_req = 'Yes'
            elif waste_generated > 7000:
                col_req = 'Yes'
            elif last_day >= 3:
                col_req = 'Yes'
            elif festival == 'Yes' and bin_fill_level > 70:
                col_req = 'Yes'
            elif special_event == 'Yes' and bin_fill_level > 70:
                col_req = 'Yes'
                
            # Update tracker
            if col_req == 'Yes':
                collection_last_day_tracker[a_id] = 0
            else:
                collection_last_day_tracker[a_id] += 1
                
            # Traffic Level Randomization
            traffic = random.choice(['Low', 'Moderate', 'High', 'Severe'])
            if a_type in ['Commercial', 'IT Hub'] and not is_weekend:
                traffic = random.choice(['Moderate', 'High', 'Severe'])
                
            row = {
                "Date": date_str,
                "Day_of_Week": day_of_week,
                "Month": month,
                "Season": season,
                "Area_ID": a_id,
                "Area_Name": a_name,
                "Area_Type": a_type,
                "Population": stats["Population"],
                "Residential_Houses": stats["Res_Houses"],
                "Commercial_Shops": stats["Comm_Shops"],
                "Restaurants": stats["Restaurants"],
                "Markets": stats["Markets"],
                "Schools": stats["Schools"],
                "Hospitals": stats["Hospitals"],
                "Tourist_Footfall": tourist_footfall,
                "Waste_Type": waste_type,
                "Temperature_C": temperature,
                "Humidity_Percentage": humidity,
                "Rainfall_mm": rainfall,
                "Holiday": holiday,
                "Festival": festival,
                "Special_Event": special_event,
                "Collection_Last_Day": last_day,
                "Bin_Capacity_kg": bin_capacity,
                "Waste_Generated_kg": waste_generated,
                "Bin_Fill_Level_Percentage": bin_fill_level,
                "Traffic_Level": traffic,
                "Collection_Required": col_req
            }
            data_rows.append(row)
            
            if len(data_rows) == 1000:
                break
        if len(data_rows) == 1000:
            break

    # 1. Generate exactly 1000 unique records
    df = pd.DataFrame(data_rows)
    
    # 14. Save automatically to Dataset/waste_dataset.csv
    # 15. Create the Dataset folder automatically if it does not exist
    dataset_dir = 'Dataset'
    os.makedirs(dataset_dir, exist_ok=True)
    
    # Using relative path format for standard output matching
    file_path = f'{dataset_dir}/waste_dataset.csv'
    df.to_csv(file_path, index=False)
    
    # 18. At the end of execution, print:
    print(f"Dataset generated successfully: {file_path}")

if __name__ == "__main__":
    generate_waste_dataset()
