"""
Step 1: Excel extraction to JSON and Images
Based on OCR/extract_excel_to_json.py but optimized for Django integration
"""

import ast
from datetime import datetime
import os
import pandas as pd
import json
from pathlib import Path
from PIL import Image
import io
import zipfile
import re
import shutil
import openpyxl
import tempfile
import logging
import pytesseract
import cv2
import numpy as np

from django.conf import settings

logger = logging.getLogger(__name__)

def extract_basic_document_info(image_path):
    """Extract basic document information like document number from ID/Passport image."""
    try:
        # Load and preprocess image
        img = cv2.imread(image_path)
        if img is None:
            return {}
        
        # Convert to grayscale and enhance contrast
        gray = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)
        clahe = cv2.createCLAHE(clipLimit=2.0, tileGridSize=(8,8))
        enhanced = clahe.apply(gray)
        
        # Apply threshold
        _, thresh = cv2.threshold(enhanced, 0, 255, cv2.THRESH_BINARY + cv2.THRESH_OTSU)
        
        # Scale up for better OCR
        scale_factor = 2
        height, width = thresh.shape
        resized = cv2.resize(thresh, (width * scale_factor, height * scale_factor), interpolation=cv2.INTER_CUBIC)
        
        # Convert back to PIL Image for OCR
        pil_image = Image.fromarray(resized)
        
        # Extract text with basic OCR
        config = '--oem 3 --psm 6'
        text = pytesseract.image_to_string(pil_image, config=config)
        
        # Look for document number patterns
        document_info = {}
        lines = text.split('\n')
        
        for line in lines:
            line = line.strip().upper()
            # Look for common document number patterns
            # KHID: Usually 9 digits
            khid_match = re.search(r'\b\d{9}\b', line)
            if khid_match:
                document_info['document_number'] = khid_match.group()
                document_info['document_type'] = 'KHID'
                break
            
            # Passport: Usually alphanumeric, 6-10 chars
            passport_match = re.search(r'\b[A-Z]\d{7,8}\b|\b[A-Z]{1,2}\d{6,8}\b', line)
            if passport_match:
                document_info['document_number'] = passport_match.group()
                document_info['document_type'] = 'PASSPORT'
                break
            
            # Look for any alphanumeric sequence that might be a document number
            general_match = re.search(r'\b[A-Z0-9]{8,12}\b', line)
            if general_match and not any(word in line for word in ['NAME', 'DATE', 'SEX', 'NATIONALITY']):
                document_info['document_number'] = general_match.group()
                document_info['document_type'] = 'UNKNOWN'
        
        return document_info
        
    except Exception as e:
        logger.warning(f"Basic document OCR failed for {image_path}: {str(e)}")
        return {}

def clean_filename(text, max_length=50):
    """Clean text to be safe for filename."""
    if not text:
        return "unnamed"
    text = re.sub(r'[^\w\s-]', '', str(text))
    text = text.strip().replace(' ', '_')
    return text[:max_length]

def extract_images_from_excel(excel_path):
    """Extract all images from Excel file (ZIP structure)."""
    images = []
    
    try:
        # Check if the file is a valid ZIP file first
        if not zipfile.is_zipfile(excel_path):
            logger.error(f"File {excel_path} is not a valid Excel file (not a ZIP archive)")
            return images
            
        with zipfile.ZipFile(excel_path, 'r') as zip_file:
            # Find all media files (both 'media/' and 'xl/media/' patterns)
            media_files = [f for f in zip_file.filelist 
                          if ('media/' in f.filename or any(f.filename.lower().endswith(ext) for ext in ['.jpg', '.jpeg', '.png', '.gif', '.bmp', '.tiff'])) 
                          and not f.is_dir()]
            media_files.sort(key=lambda x: x.filename)
            
            logger.info(f"Found {len(media_files)} images in Excel file")
            
            for idx, file_info in enumerate(media_files):
                # Read image data
                image_data = zip_file.read(file_info.filename)
                
                # Get image info
                img = Image.open(io.BytesIO(image_data))
                extension = f".{img.format.lower()}" if img.format else '.png'
                
                images.append({
                    "data": image_data,
                    "width": img.width,
                    "height": img.height,
                    "format": img.format.lower() if img.format else 'png',
                    "extension": extension,
                    "index": idx
                })
                
                logger.info(f"  Image {idx + 1}: {img.width}x{img.height}px {extension}")
                
    except Exception as e:
        logger.error(f"Error extracting images: {e}")
    
    return images

def detect_image_positions(excel_path, num_images=0):
    """Detect which cells contain images by checking for #VALUE! or formula errors.
    
    Args:
        excel_path: Path to Excel file
        num_images: Number of images found in the Excel ZIP (for fallback logic)
    """
    try:
        wb = openpyxl.load_workbook(excel_path, data_only=False)
    except Exception as e:
        logger.error(f"Failed to load Excel file {excel_path}: {e}")
        raise ValueError(f"Invalid Excel file: {e}")
    
    try:
        ws = wb['Workers'] if 'Workers' in wb.sheetnames else wb.active
        logger.info(f"Using worksheet: {ws.title}")
    except Exception as e:
        logger.warning(f"Error accessing worksheet: {e}, using active sheet")
        ws = wb.active
        logger.info(f"Using active worksheet: {ws.title}")
        
    # Log worksheet info
    logger.info(f"Worksheet max_row: {ws.max_row}, max_column: {ws.max_column}")
    logger.info(f"Worksheet sheet names: {wb.sheetnames}")
    
    # Get column indices
    cols = {}
    for cell in ws[1]:
        if cell.value:
            cols[cell.value] = cell.column
    
    # Track image positions
    image_positions = []
    
    # Get all potential image columns dynamically from the worksheet
    image_columns_candidates = ['PHOTO', 'IDKH/PASSPORT', 'WORKINGPERMIT', 'VISA', 'ID', 'PASSPORT', 'DOCUMENT']
    actual_image_columns = []
    
    for col_name in image_columns_candidates:
        if col_name in cols:
            actual_image_columns.append((col_name, cols[col_name]))
    
    # Sort by column number to maintain Excel order
    actual_image_columns.sort(key=lambda x: x[1])
    logger.info(f"Found potential image columns: {[col[0] for col in actual_image_columns]}")
    
    # Check each row for image placeholders
    for row_idx in range(2, ws.max_row + 1):
        row_images = []
        
        # Check all potential image columns
        for col_name, col_idx in actual_image_columns:
            cell = ws.cell(row=row_idx, column=col_idx)
            
            # Debug: log what's actually in these cells
            logger.info(f"Row {row_idx}, Column {col_name} (col {col_idx}): cell.value = '{cell.value}' (type: {type(cell.value)})")
            
            # Check if cell has #VALUE! or similar (indicates image)
            # Also check for other common image indicators
            if cell.value:
                cell_str = str(cell.value).strip()
                # Check various image indicators
                is_image_indicator = (
                    cell_str == '#VALUE!' or 
                    '=IMAGE' in cell_str.upper() or
                    cell_str == '=IMAGE()' or
                    cell_str.startswith('=EMBED') or
                    cell_str.startswith('=_xlfn.IMAGE') or
                    # Sometimes Excel shows as empty string when image is present
                    (cell_str == '' and col_name in ['PHOTO', 'IDKH/PASSPORT', 'WORKINGPERMIT', 'VISA'])
                )
                
                if is_image_indicator:
                    logger.info(f"✓ Found image indicator in {col_name} at row {row_idx}: '{cell.value}'")
                    row_images.append((col_name, col_idx))
                else:
                    # Log what was found instead
                    if cell_str:
                        logger.info(f"  Cell contains: '{cell_str}' - not recognized as image marker")
            else:
                # Check if this is None but in an image column - might still have image
                if col_name in ['PHOTO', 'IDKH/PASSPORT', 'WORKINGPERMIT', 'VISA']:
                    logger.info(f"  Cell value is None in image column {col_name}")
        
        if row_images:
            name_cell = ws.cell(row=row_idx, column=cols.get('NAME', 2))
            # Sort by column number to ensure correct order
            row_images.sort(key=lambda x: x[1])
            image_positions.append({
                'row': row_idx,
                'name': name_cell.value,
                'columns': [col[0] for col in row_images]  # Just column names in order
            })
            logger.info(f"Row {row_idx} ({name_cell.value}): Found images in {[col[0] for col in row_images]}")
    
    # Also check for embedded objects/drawings in worksheet
    logger.info(f"Checking worksheet for embedded drawings/images...")
    if hasattr(ws, '_images') and ws._images:
        logger.info(f"Found {len(ws._images)} embedded image objects in worksheet")
        for i, img_obj in enumerate(ws._images):
            logger.info(f"  Image object {i}: {img_obj}")
    else:
        logger.info("No embedded image objects found in worksheet._images")
    
    # Check for drawing parts
    if hasattr(ws, '_drawing') and ws._drawing:
        logger.info(f"Worksheet has drawing object: {ws._drawing}")
    else:
        logger.info("No drawing object found")
    
    # FALLBACK: If no image positions detected but we know there are images in the ZIP
    # Create a fallback mapping assuming images are distributed to valid rows
    if not image_positions:
        logger.warning("No #VALUE! markers found. Attempting fallback image position detection...")
        
        # Count valid data rows (rows with NAME)
        valid_rows = []
        for row_idx in range(2, ws.max_row + 1):
            name_cell = ws.cell(row=row_idx, column=cols.get('NAME', 2))
            if name_cell.value and str(name_cell.value).strip():
                valid_rows.append(row_idx)
        
        logger.info(f"Found {len(valid_rows)} valid data rows: {valid_rows}")
        
        # Smart fallback: Detect pattern from number of images vs rows
        # Common patterns:
        # - 2 images per row: IDKH/PASSPORT + PHOTO
        # - 3 images per row: IDKH/PASSPORT + PHOTO + VISA/WORKINGPERMIT
        # - 4 images per row: All columns
        
        images_per_row = num_images / len(valid_rows) if valid_rows else 0
        logger.info(f"Images per row ratio: {images_per_row:.2f} ({num_images} images / {len(valid_rows)} rows)")
        
        for row_idx in valid_rows:
            name_cell = ws.cell(row=row_idx, column=cols.get('NAME', 2))
            
            # Determine columns based on ratio
            if images_per_row >= 3.5:
                # 4 images per row - all columns
                fallback_columns = ['IDKH/PASSPORT', 'WORKINGPERMIT', 'VISA', 'PHOTO']
            elif images_per_row >= 2.5:
                # 3 images per row
                fallback_columns = ['IDKH/PASSPORT', 'WORKINGPERMIT', 'VISA']
            elif images_per_row >= 1.5:
                # 2 images per row - most common scenario
                fallback_columns = ['IDKH/PASSPORT', 'PHOTO']
            else:
                # 1 image per row - assume passport/ID
                fallback_columns = ['IDKH/PASSPORT']
            
            # Only include columns that actually exist in the Excel
            fallback_columns = [col for col in fallback_columns if col in cols]
            
            if fallback_columns:
                image_positions.append({
                    'row': row_idx,
                    'name': name_cell.value,
                    'columns': fallback_columns
                })
                logger.info(f"FALLBACK: Row {row_idx} ({name_cell.value}): Assumed images in {fallback_columns}")
    else:
        logger.info(f"Found {len(image_positions)} image positions using cell detection method")
    
    wb.close()
    return image_positions

def extract_excel_to_json_and_images(excel_file_path, progress_tracker=None):
    """
    Step 1: Extract Excel to JSON + Images (NO MRZ processing yet)
    Returns: (json_path, images_dir, record_count, image_count)
    """
    media_root = getattr(settings, 'MEDIA_ROOT', '')
    
    # Create timestamped filenames
    timestamp = datetime.now().strftime('%Y%m%d_%H%M%S')
    json_filename = f"worker_eforms_{timestamp}.json"
    
    # Create directories
    json_dir = os.path.join(media_root, 'worker_import_json')
    images_dir = os.path.join(media_root, 'worker_import_photos')
    
    os.makedirs(json_dir, exist_ok=True)
    os.makedirs(images_dir, exist_ok=True)
    
    json_path = os.path.join(json_dir, json_filename)
    
    # Update progress
    if progress_tracker:
        progress_tracker.update(
            stage='extracting_excel',
            stage_message='Extracting images from Excel file...'
        )
    
    # Verify Excel file exists
    excel_path = Path(excel_file_path)
    if not excel_path.exists():
        raise FileNotFoundError(f"Excel file '{excel_path}' not found!")
    
    # Check file extension
    if not excel_path.suffix.lower() in ['.xlsx', '.xls']:
        raise ValueError(f"Invalid file format. Expected .xlsx or .xls, got {excel_path.suffix}")
    
    logger.info(f"Starting Excel extraction: {excel_path}")
    
    # Extract images first
    images = extract_images_from_excel(excel_path)
    logger.info(f"Found {len(images)} images in Excel ZIP structure")
    
    # Debug: log details about found images
    for i, img in enumerate(images):
        logger.info(f"Image {i+1}: index={img.get('index')}, format={img.get('format')}, size={len(img.get('data', b''))} bytes")
    
    # Update progress
    if progress_tracker:
        progress_tracker.update(
            stage='detecting_positions',
            stage_message='Detecting image positions in Excel...'
        )
    
    # Detect where images should go (pass number of images for fallback logic)
    image_positions = detect_image_positions(excel_path, num_images=len(images))
    
    # FALLBACK: If we have images but no detected positions, create fallback mapping
    if len(images) > 0 and len(image_positions) == 0:
        logger.warning(f"FALLBACK ACTIVATED: Found {len(images)} images but no cell markers. Creating automatic mapping...")
        
        # Read Excel to get valid rows
        try:
            df_preview = pd.read_excel(excel_path, sheet_name='Workers')
        except:
            df_preview = pd.read_excel(excel_path)
        
        # Create fallback mapping for valid rows
        for idx, row in df_preview.iterrows():
            if pd.notna(row.get('NAME')) and str(row.get('NAME')).strip():
                row_num = idx + 2  # Excel row (1-indexed + header)
                image_positions.append({
                    'row': row_num,
                    'name': row.get('NAME'),
                    'columns': ['IDKH/PASSPORT']  # Default to passport column
                })
                logger.info(f"FALLBACK: Row {row_num} ({row.get('NAME')}): Mapped to IDKH/PASSPORT")
        
        logger.info(f"FALLBACK: Created {len(image_positions)} automatic image mappings")
    
    logger.info(f"Image mapping detected:")
    for pos in image_positions:
        logger.info(f"  Row {pos['row']} ({pos['name'] or f'Worker {pos['row']-1}'}): {', '.join(pos['columns'])}")
    
    # Read Excel data
    logger.info(f"Reading Excel data...")
    try:
        df = pd.read_excel(excel_path, sheet_name='Workers')
    except Exception as e:
        # Fallback to default sheet if 'Workers' sheet doesn't exist
        logger.warning(f"'Workers' sheet not found, trying default sheet: {e}")
        try:
            df = pd.read_excel(excel_path)
        except Exception as e2:
            logger.error(f"Failed to read Excel file: {e2}")
            raise ValueError(f"Cannot read Excel file: {e2}")
    logger.info(f"Total rows: {len(df)}")
    
    # Preserve original Excel column order
    original_column_order = list(df.columns)
    logger.info(f"Original Excel column order: {original_column_order}")
    
    # Update progress
    if progress_tracker:
        progress_tracker.update(
            stage='processing_records',
            stage_message='Processing Excel records...'
        )
    
    # Calculate total expected images vs available images
    total_expected_positions = sum(len(pos['columns']) for pos in image_positions)
    total_available_images = len(images)
    
    logger.info(f"Image distribution analysis:")
    logger.info(f"  Available images: {total_available_images}")
    logger.info(f"  Expected positions: {total_expected_positions}")
    logger.info(f"  Distribution strategy needed: {'SMART' if total_available_images != total_expected_positions else 'SIMPLE'}")
    
    # Create smart distribution plan
    if total_available_images < total_expected_positions:
        # Not enough unique images - but Excel might reuse images
        # Strategy: Distribute all available images, then reuse the last image for remaining positions
        priority_order = ['IDKH/PASSPORT', 'PHOTO', 'WORKINGPERMIT', 'VISA']
        
        # Create a flat list of all positions with priorities
        all_positions = []
        for pos in image_positions:
            for col_name in pos['columns']:
                priority = priority_order.index(col_name) if col_name in priority_order else 999
                all_positions.append({
                    'row': pos['row'],
                    'name': pos['name'],
                    'column': col_name,
                    'priority': priority
                })
        
        # Sort by priority, then by row
        all_positions.sort(key=lambda x: (x['priority'], x['row']))
        
        # Simple row-by-row mapping: assign images in Excel reading order
        # Row 1: IDKH/PASSPORT then PHOTO, Row 2: IDKH/PASSPORT then PHOTO, etc.
        distribution_plan = []
        
        # Group by row and sort within each row by column position
        position_by_row = {}
        for pos in all_positions:
            if pos['row'] not in position_by_row:
                position_by_row[pos['row']] = []
            position_by_row[pos['row']].append(pos)
        
        # Sort each row's positions by column type order (IDKH/PASSPORT first, then PHOTO)
        for row_num in position_by_row:
            position_by_row[row_num].sort(key=lambda x: priority_order.index(x['column']))
        
        # Assign images sequentially through rows
        image_index = 0
        for row_num in sorted(position_by_row.keys()):
            for pos in position_by_row[row_num]:
                if image_index < total_available_images:
                    # Use next available image
                    current_image_index = image_index
                    reused = False
                    image_index += 1
                else:
                    # Need to reuse - for photos, reuse the first photo image
                    if pos['column'] == 'PHOTO':
                        # Find the first PHOTO assignment and reuse that image
                        first_photo = next((p for p in distribution_plan if p['column'] == 'PHOTO'), None)
                        if first_photo:
                            current_image_index = first_photo['image_index']
                        else:
                            current_image_index = 1  # Assume image index 1 is a photo
                    else:
                        # For ID documents, this shouldn't happen with our priority system
                        current_image_index = image_index - 1
                    reused = True
                
                distribution_plan.append({
                    **pos,
                    'image_index': current_image_index,
                    'reused': reused
                })
        
        logger.info(f"Smart distribution plan with image reuse:")
        for i, plan in enumerate(distribution_plan):
            reuse_note = " (REUSED)" if plan['reused'] else ""
            logger.info(f"  {i+1}. Row {plan['row']} ({plan['name']}) -> {plan['column']} -> Image {plan['image_index']+1}{reuse_note}")
    else:
        # Simple case - enough images for all positions
        distribution_plan = None
    
    # Process records (NO MRZ processing yet)
    records = []
    image_index = 0
    
    for idx, row in df.iterrows():
        # Skip rows with empty NAME field
        if pd.isna(row.get('NAME')) or row.get('NAME') == '' or str(row.get('NAME')).strip() == '':
            continue
            
        # Check if row has valid data (at least NO field)
        if pd.notna(row.get('NO')):
            record = {}
            
            # Convert all fields
            for col in df.columns:
                value = row[col]
                
                if pd.isna(value):
                    record[col] = None
                elif isinstance(value, pd.Timestamp):
                    record[col] = value.strftime('%Y-%m-%d')
                elif hasattr(value, 'item'):  # numpy type
                    record[col] = value.item()
                # Skip #VALUE! or =IMAGE() placeholders
                elif str(value) in ['#VALUE!', '=IMAGE()']:
                    record[col] = None
                else:
                    record[col] = value
            
            # Find image mapping for this row
            row_num = idx + 2  # Excel row number (1-indexed + header)
            row_image_info = next((p for p in image_positions if p['row'] == row_num), None)
            
            if row_image_info:
                worker_id = clean_filename(record.get('NAME')) if record.get('NAME') else f"worker_{int(record.get('NO', idx + 1))}"
                
                # Use smart distribution plan if available
                if distribution_plan:
                    # Get assignments for this worker from the distribution plan
                    worker_assignments = [plan for plan in distribution_plan if plan['row'] == row_num]
                    
                    # Process each assignment
                    for assignment in worker_assignments:
                        col_name = assignment['column']
                        img_idx = assignment['image_index']
                        is_reused = assignment['reused']
                        
                        if img_idx < len(images):
                            img = images[img_idx]
                            
                            # Create filename - include reuse indicator if needed
                            base_name = f"{worker_id}_{col_name.lower().replace('/', '_')}"
                            if is_reused:
                                base_name += "_reused"
                            filename = f"{base_name}{img['extension']}"
                            
                            # Save image (even if reused, save with different filename)
                            filepath = os.path.join(images_dir, filename)
                            try:
                                with open(filepath, 'wb') as f:
                                    f.write(img.get('data', b''))
                                
                                # Extract basic document info for ID/PASSPORT images
                                basic_doc_info = {}
                                if col_name == 'IDKH/PASSPORT':
                                    basic_doc_info = extract_basic_document_info(filepath)
                                
                                # Add image info to the correct column
                                record[col_name] = {
                                    "filename": filename,
                                    "path": filepath.replace('\\', '/'),
                                    "width": img.get('width', 0),
                                    "height": img.get('height', 0),
                                    "format": img.get('format', 'jpg'),
                                    "mrz_processed": False,
                                    "source_image_index": img_idx,
                                    "reused": is_reused,
                                    **basic_doc_info  # Add document number and type if found
                                }
                                
                                reuse_note = " (REUSED)" if is_reused else ""
                                logger.info(f"  Row {row_num}: {worker_id} -> {col_name}: {filename}{reuse_note}")
                            except Exception as e:
                                logger.error(f"Error saving image {filename}: {e}")
                else:
                    # Simple case - sequential assignment
                    actual_columns = row_image_info['columns']
                    
                    # Distribute images to the determined columns
                    for col_idx, col_name in enumerate(actual_columns):
                        if image_index < len(images):
                            img = images[image_index]
                            
                            # Create filename using NAME only (add number if multiple images for same person)
                            if len(actual_columns) > 1:
                                # Multiple images for this person, add index
                                filename = f"{worker_id}_{col_idx + 1}{img['extension']}"
                            else:
                                # Single image for this person
                                filename = f"{worker_id}{img['extension']}"
                            
                            # Save image
                            filepath = os.path.join(images_dir, filename)
                            try:
                                with open(filepath, 'wb') as f:
                                    f.write(img.get('data', b''))
                                
                                # Extract basic document info for ID/PASSPORT images
                                basic_doc_info = {}
                                if col_name == 'IDKH/PASSPORT':
                                    basic_doc_info = extract_basic_document_info(filepath)
                                
                                # Add image info to the correct column (NO MRZ yet)
                                record[col_name] = {
                                    "filename": filename,
                                    "path": filepath.replace('\\', '/'),
                                    "width": img.get('width', 0),
                                    "height": img.get('height', 0),
                                    "format": img.get('format', 'jpg'),
                                    "mrz_processed": False,  # Mark as not yet processed
                                    **basic_doc_info  # Add document number and type if found
                                }
                                
                                logger.info(f"  Row {row_num}: {worker_id} -> {col_name}: {filename}")
                            except Exception as e:
                                logger.error(f"Error saving image {filename}: {e}")
                                # Continue processing even if one image fails
                            
                            image_index += 1
            
            records.append(record)
    
    # Create JSON output with metadata including original column order
    output_data = {
        'records': records,
        'metadata': {
            'original_column_order': original_column_order,
            'total_records': len(records),
            'total_images': total_expected_positions if distribution_plan else image_index,
            'total_unique_images': total_available_images,
            'images_reused': total_expected_positions > total_available_images,
            'extraction_timestamp': datetime.now().isoformat()
        }
    }
    
    # Save to JSON (without MRZ data yet)
    with open(json_path, 'w', encoding='utf-8') as f:
        json.dump(output_data, f, indent=2, ensure_ascii=False)
    
    # Log the JSON data BEFORE MRZ processing (Step 1 Output)
    logger.info(f"\n{'='*60}")
    logger.info(f"STEP 1 - JSON DATA BEFORE MRZ PROCESSING:")
    logger.info(f"{'='*60}")
    if records:
        # Log first record in detail
        logger.info(f"First record complete JSON:")
        logger.info(json.dumps(records[0], indent=2, ensure_ascii=False, default=str))
        
        # Log summary of all records' image fields
        logger.info(f"\nImage field summary for all {len(records)} records:")
        for i, record in enumerate(records):
            worker_name = record.get('NAME', f'Worker {i+1}')
            image_summary = []
            
            # Check each image field
            for field in ['IDKH/PASSPORT', 'PHOTO', 'WORKINGPERMIT', 'VISA']:
                if record.get(field) and isinstance(record[field], dict):
                    img_info = record[field]
                    if img_info.get('filename'):
                        doc_num = img_info.get('document_number', '')
                        doc_type = img_info.get('document_type', '')
                        doc_info = f" [{doc_type}: {doc_num}]" if doc_num else ""
                        image_summary.append(f"{field}: {img_info['filename']}{doc_info}")
            
            if image_summary:
                logger.info(f"  {i+1}. {worker_name}: {', '.join(image_summary)}")
            else:
                logger.info(f"  {i+1}. {worker_name}: No images")
    logger.info(f"{'='*60}\n")
    
    # Update progress
    if progress_tracker:
        progress_tracker.update(
            stage='completed_extraction',
            stage_message=f'Step 1 complete: Extracted {len(records)} records with {image_index} images'
        )
    
    # Calculate final image count
    total_images_assigned = total_expected_positions if distribution_plan else image_index
    
    # Print summary
    logger.info(f"=== STEP 1 - EXCEL EXTRACTION COMPLETE ===")
    logger.info(f"- Data saved to: {json_path}")
    logger.info(f"- Images saved to: {images_dir}/")
    logger.info(f"- Total records: {len(records)}")
    logger.info(f"- Total images assigned: {total_images_assigned}")
    logger.info(f"- Unique images found in Excel: {len(images)}")
    logger.info(f"- Image positions detected: {len(image_positions)}")
    if distribution_plan:
        logger.info(f"- Image reuse applied: {total_expected_positions - len(images)} images reused")
    
    # Debug information
    if len(images) > 0:
        logger.info(f"- Found {len(images)} unique images in Excel ZIP structure")
        logger.info(f"- Image formats: {[img.get('format', 'unknown') for img in images[:3]]}")
    else:
        logger.warning("- No images found in Excel file ZIP structure")
        
    if len(image_positions) > 0:
        logger.info(f"- Image positions for rows: {[pos['row'] for pos in image_positions]}")
    else:
        logger.warning("- No image position markers (#VALUE!, =IMAGE()) found in Excel cells")
    
    return json_path, images_dir, len(records), total_images_assigned