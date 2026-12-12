#!/usr/bin/env python3
"""
Generate markdown report from Late Glacial European Lithics JSON results.
"""

import json
import yaml
from pathlib import Path
from datetime import datetime

# Paths
BASE_DIR = Path("C:/Users/John/OneDrive - Pacific Crest Real Estate/Documents/pan-European_classification")
RESULTS_DIR = BASE_DIR / "results"
FIELDS_PATH = BASE_DIR / "fields.yaml"
OUTPUT_DIR = BASE_DIR / "Late Glacial European Lithics (15-11 ka BP)"
OUTPUT_DIR.mkdir(exist_ok=True)

# Load fields.yaml
with open(FIELDS_PATH, 'r', encoding='utf-8') as f:
    fields_data = yaml.safe_load(f)

# Build category mapping from fields.yaml
CATEGORY_MAPPING = {}
for cat in fields_data['categories']:
    cat_name = cat['name']
    keys = [cat_name.lower().replace(' ', '_')]
    # Add likely JSON key variants
    if cat_name == "Basic Info":
        keys.extend(["basic_info", "basic info", "basic"])
    elif cat_name == "Diagnostic Toolkit":
        keys.extend(["diagnostic_toolkit", "diagnostic_tools", "armatures"])
    elif cat_name == "Production Technology":
        keys.extend(["production_technology", "technology", "core_technology"])
    elif cat_name == "Subsistence & Adaptation":
        keys.extend(["subsistence_adaptation", "subsistence", "adaptation"])
    elif cat_name == "Relationships & Evolution":
        keys.extend(["relationships_evolution", "relationships", "evolution"])
    elif cat_name == "Key References":
        keys.extend(["key_references", "references", "refs"])
    CATEGORY_MAPPING[cat_name] = keys

# Field definitions lookup
FIELD_DEFS = {}
for cat in fields_data['categories']:
    for field in cat['fields']:
        FIELD_DEFS[field['name']] = {
            'description': field['description'],
            'required': field.get('required', False),
            'type': field.get('type', 'string'),
            'category': cat['name']
        }

def load_json_files():
    """Load all JSON files from results directory."""
    results = {}
    for json_file in sorted(RESULTS_DIR.glob("*.json")):
        with open(json_file, 'r', encoding='utf-8') as f:
            data = json.load(f)
        # Use filename stem as item name
        item_name = json_file.stem
        # Clean up name for display
        display_name = item_name.replace('_', ' ')
        results[display_name] = data
    return results

def get_field_value(item_data, field_name):
    """Get field value from item data, handling nested structures."""
    # Check top level
    if field_name in item_data:
        return item_data[field_name]
    # Check category mappings
    for cat_name, keys in CATEGORY_MAPPING.items():
        for key in keys:
            if key in item_data:
                cat_data = item_data[key]
                if isinstance(cat_data, dict) and field_name in cat_data:
                    return cat_data[field_name]
    # Check all nested dicts
    for key, value in item_data.items():
        if isinstance(value, dict) and field_name in value:
            return value[field_name]
    return None

def format_value(value, field_name=None):
    """Format a value for markdown output."""
    if value is None:
        return ""
    if isinstance(value, str):
        if "[uncertain]" in value:
            return ""
        if len(value) > 120:
            return value[:120] + "..."
        return value
    if isinstance(value, list):
        if not value:
            return ""
        if all(isinstance(v, dict) for v in value):
            lines = []
            for d in value[:5]:
                parts = [f"{k}: {v}" for k, v in d.items() if v]
                lines.append(" | ".join(parts))
            return "<br>".join(lines)
        if len(value) <= 3:
            return ", ".join(str(v) for v in value)
        return "<br>".join(f"- {v}" for v in value)
    if isinstance(value, dict):
        parts = [f"{k}: {v}" for k, v in value.items() if v]
        return "; ".join(parts) if parts else ""
    return str(value)

def is_uncertain(item_data, field_name):
    """Check if field is uncertain."""
    # Check if value contains [uncertain]
    val = get_field_value(item_data, field_name)
    if isinstance(val, str) and "[uncertain]" in val:
        return True
    # Check uncertain array
    if "uncertain" in item_data and isinstance(item_data["uncertain"], list):
        if field_name in item_data["uncertain"]:
            return True
    return False

def slugify(name):
    """Create URL-safe slug."""
    import re
    s = name.lower().replace(' ', '-')
    s = re.sub(r'[^a-z0-9\-]', '', s)
    return s

def main():
    items = load_json_files()
    print(f"Loaded {len(items)} items")
    
    # Build report
    lines = []
    lines.append(f"# {OUTPUT_DIR.name} - Summary Report")
    lines.append(f"*Generated: {datetime.now().strftime('%Y-%m-%d %H:%M')}*")
    lines.append("")
    
    # Table of Contents
    lines.append("## Table of Contents")
    lines.append("")
    
    # Use time_range and geographic_distribution as summary fields
    for i, (name, data) in enumerate(items.items(), 1):
        time_range = get_field_value(data, "time_range") or "N/A"
        geo = get_field_value(data, "geographic_distribution") or "N/A"
        time_str = format_value(time_range)
        geo_str = format_value(geo)
        anchor = slugify(name)
        lines.append(f"{i}. [{name}](#{anchor}) — {time_str} | {geo_str}")
    
    lines.append("")
    lines.append("---")
    lines.append("")
    
    # Detailed content by category
    for cat in fields_data['categories']:
        cat_name = cat['name']
        lines.append(f"# {cat_name}")
        lines.append("")
        
        for field in cat['fields']:
            field_name = field['name']
            field_desc = field['description']
            required = "**Required**" if field.get('required', False) else "Optional"
            
            lines.append(f"## {field_name} ({required})")
            lines.append(f"*{field_desc}*")
            lines.append("")
            
            # Table header
            lines.append("| Item | Value |")
            lines.append("|------|-------|")
            
            has_data = False
            for name, data in items.items():
                if is_uncertain(data, field_name):
                    continue
                val = get_field_value(data, field_name)
                if val is not None and val != "":
                    formatted = format_value(val, field_name)
                    if formatted:
                        lines.append(f"| {name} | {formatted} |")
                        has_data = True
            
            if not has_data:
                lines.append("| *(no certain data available)* | |")
            
            lines.append("")
    
    # Uncertain fields summary
    lines.append("# Uncertain Fields Summary")
    lines.append("")
    for name, data in items.items():
        if "uncertain" in data and isinstance(data["uncertain"], list) and data["uncertain"]:
            lines.append(f"## {name}")
            for field in data["uncertain"]:
                lines.append(f"- {field}")
            lines.append("")
    
    # Write report
    report_path = OUTPUT_DIR / "report.md"
    with open(report_path, 'w', encoding='utf-8') as f:
        f.write("\n".join(lines))
    
    print(f"Report written to: {report_path}")
    print(f"Lines: {len(lines)}")

if __name__ == "__main__":
    main()