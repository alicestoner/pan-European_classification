#!/usr/bin/env python3
"""
Generate markdown report from Late Glacial European Lithics research results.
Reads JSON files from results/, fields.yaml for structure, and creates report.md.
"""

import json
import yaml
import os
from pathlib import Path
from datetime import datetime


def load_fields_structure(fields_path):
    """Load field categories and structure from fields.yaml"""
    with open(fields_path, 'r', encoding='utf-8') as f:
        data = yaml.safe_load(f)
    return data.get('categories', [])


def load_results(results_dir):
    """Load all JSON result files from results directory"""
    results = {}
    json_files = list(Path(results_dir).glob('*.json'))
    
    for json_file in json_files:
        with open(json_file, 'r', encoding='utf-8') as f:
            data = json.load(f)
        # Use filename without extension as key
        name = json_file.stem
        results[name] = data
    
    return results


def should_skip_field(field_name, value, uncertain_fields):
    """Determine if a field should be skipped based on uncertainty markers"""
    # Skip if field is in uncertain list
    if field_name in uncertain_fields:
        return True
    
    # Skip if value contains [uncertain]
    if isinstance(value, str) and '[uncertain]' in value:
        return True
    
    # Skip if value is a list and any item contains [uncertain]
    if isinstance(value, list):
        for item in value:
            if isinstance(item, str) and '[uncertain]' in item:
                return True
    
    return False


def format_value(value):
    """Format a value for markdown display"""
    if isinstance(value, list):
        if not value:
            return "*(empty list)*"
        return '\n'.join(f'- {item}' for item in value)
    elif isinstance(value, str):
        if not value.strip():
            return "*(empty)*"
        return value
    else:
        return str(value)


def generate_toc(categories, results, field_summary_fields):
    """Generate table of contents with anchor links"""
    toc_lines = ['## Table of Contents\n']
    
    # Add summary metrics table if we have summary fields
    if field_summary_fields:
        toc_lines.append('### Quick Comparison\n')
        toc_lines.append('| Culture | ' + ' | '.join(field_summary_fields) + ' |')
        toc_lines.append('|' + '---|' * (len(field_summary_fields) + 1))
        
        for culture_name in sorted(results.keys()):
            row = [culture_name]
            for field in field_summary_fields:
                # Find this field's value for this culture
                val = ''
                for cat in categories:
                    for f in cat['fields']:
                        if f['name'] == field:
                            data = results[culture_name]
                            if field in data:
                                v = data[field]
                                if isinstance(v, list):
                                    val = ', '.join(str(x) for x in v[:2]) + ('...' if len(v) > 2 else '')
                                elif isinstance(v, str):
                                    val = v[:80] + ('...' if len(v) > 80 else '')
                                else:
                                    val = str(v)
                            break
                row.append(val)
            toc_lines.append('| ' + ' | '.join(row) + ' |')
        toc_lines.append('')
    
    # Main TOC with anchor links
    toc_lines.append('### Detailed Sections\n')
    for cat in categories:
        cat_name = cat['name']
        cat_anchor = cat_name.lower().replace(' ', '-').replace('&', '').replace('/', '')
        toc_lines.append(f'- [{cat_name}](#{cat_anchor})')
        for f in cat['fields']:
            field_name = f['name']
            field_anchor = field_name.lower().replace(' ', '-').replace('_', '-')
            toc_lines.append(f'  - [{field_name}](#{field_anchor})')
    toc_lines.append('')
    
    return '\n'.join(toc_lines)


def generate_detailed_content(categories, results):
    """Generate detailed content by field category"""
    content_lines = []
    
    for cat in categories:
        cat_name = cat['name']
        cat_anchor = cat_name.lower().replace(' ', '-').replace('&', '').replace('/', '')
        content_lines.append(f'## {cat_name} {{#{cat_anchor}}}')
        content_lines.append('')
        
        for f in cat['fields']:
            field_name = f['name']
            field_desc = f.get('description', '')
            field_anchor = field_name.lower().replace(' ', '-').replace('_', '-')
            
            content_lines.append(f'### {field_name} {{#{field_anchor}}}')
            if field_desc:
                content_lines.append(f'*{field_desc}*')
            content_lines.append('')
            
            # Create comparison table for this field across all cultures
            content_lines.append('| Culture | Value |')
            content_lines.append('|---|---|')
            
            for culture_name in sorted(results.keys()):
                data = results[culture_name]
                uncertain_fields = data.get('uncertain', [])
                
                # Check if we should skip this field for this culture
                should_skip = False
                if field_name in data:
                    should_skip = should_skip_field(field_name, data[field_name], uncertain_fields)
                
                if should_skip:
                    content_lines.append(f'| {culture_name} | *[skipped - uncertain]* |')
                elif field_name in data:
                    val = format_value(data[field_name])
                    # Escape pipe characters in value for table
                    val_escaped = val.replace('|', '\\|').replace('\n', '<br>')
                    content_lines.append(f'| {culture_name} | {val_escaped} |')
                else:
                    content_lines.append(f'| {culture_name} | *[not available]* |')
            
            content_lines.append('')
            content_lines.append('---')
            content_lines.append('')
    
    return '\n'.join(content_lines)


def main():
    base_dir = Path(r'C:/Users/John/OneDrive - Pacific Crest Real Estate/Documents/pan-European_classification')
    results_dir = base_dir / 'results'
    fields_path = base_dir / 'fields.yaml'
    output_dir = base_dir / 'Late Glacial European Lithics (15-11 ka BP)'
    output_path = output_dir / 'report.md'
    
    print(f'Loading fields structure from {fields_path}')
    categories = load_fields_structure(fields_path)
    
    print(f'Loading results from {results_dir}')
    results = load_results(results_dir)
    print(f'Loaded {len(results)} cultures: {", ".join(sorted(results.keys()))}')
    
    # Determine summary fields for quick comparison table
    # Use: time_range, geographic_distribution, diagnostic_armatures (first 2 items)
    field_summary_fields = ['time_range', 'chronozone', 'diagnostic_armatures']
    
    print('Generating report...')
    
    # Build report
    report_lines = [
        f'# Late Glacial European Lithics (15-11 ka BP) - Research Report',
        f'',
        f'*Generated on {datetime.now().strftime("%Y-%m-%d %H:%M:%S")}*',
        f'',
        f'This report synthesizes research on 10 Late Glacial European lithic cultures/technocomplexes',
        f'spanning approximately 15,000-10,000 cal BP. Data compiled from systematic literature review',
        f'and expert knowledge across archaeological sources.',
        f'',
        f'---\n',
    ]
    
    # Table of Contents
    report_lines.append(generate_toc(categories, results, field_summary_fields))
    report_lines.append('---\n')
    
    # Detailed content
    report_lines.append(generate_detailed_content(categories, results))
    
    # Sources and References section
    report_lines.append('## Sources and References\n')
    report_lines.append('Primary references for each culture are listed in the "Key References" section above.')
    report_lines.append('Key synthesizing works include:')
    report_lines.append('')
    report_lines.append('1. Eriksen, B.V. et al. (eds.) 2019. *The Final Palaeolithic of Northern Eurasia*. Jutland Archaeological Society Publications.')
    report_lines.append('2. Riede, F. et al. 2024. A quantitative analysis of Final Palaeolithic/earliest Mesolithic cultural taxonomy and evolution in Europe. *PLOS ONE* 19(2): e0299512.')
    report_lines.append('3. Hussain, S.T. et al. 2023. A pan-European dataset revealing variability in lithic technology, toolkits, and artefact shapes ~15-11 kya. *Scientific Data* 10: 652.')
    report_lines.append('4. Ivanovaitė, L. 2020. All these Fantastic Cultures? Research History and Regionalization in the Late Palaeolithic Tanged Point Cultures of Eastern Europe. *European Journal of Archaeology* 23(3): 374-396.')
    report_lines.append('5. Kozłowski, S.K. 1999. Tanged Point Cultures synthesis. In: *Le Paléolithique supérieur européen*.')
    report_lines.append('')
    report_lines.append('---\n')
    report_lines.append('*End of Report*')
    
    # Write report
    with open(output_path, 'w', encoding='utf-8') as f:
        f.write('\n'.join(report_lines))
    
    print(f'Report written to {output_path}')
    print('Done!')


if __name__ == '__main__':
    main()