#!/usr/bin/env python3
"""
Convert markdown document to PDF with professional styling
"""

import markdown
from weasyprint import HTML, CSS
import os

def markdown_to_pdf(markdown_file, output_file):
    """Convert markdown file to PDF with styling"""
    
    # Read markdown file
    with open(markdown_file, 'r', encoding='utf-8') as f:
        md_content = f.read()
    
    # Convert markdown to HTML
    html_content = markdown.markdown(
        md_content,
        extensions=['tables', 'toc', 'codehilite']
    )
    
    # Create complete HTML document with styling
    full_html = f"""
    <!DOCTYPE html>
    <html>
    <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Why Row-Level Security is Essential for BRAHMO</title>
        <style>
            @page {{
                size: A4;
                margin: 2cm;
                @bottom-center {{
                    content: "Page " counter(page) " of " counter(pages);
                    font-size: 10pt;
                    color: #666;
                }}
            }}
            
            body {{
                font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
                line-height: 1.6;
                color: #333;
                font-size: 11pt;
                max-width: 8.5in;
                margin: 0 auto;
            }}
            
            h1 {{
                color: #1a5490;
                font-size: 28pt;
                margin-top: 0;
                margin-bottom: 10pt;
                page-break-after: avoid;
                border-bottom: 3px solid #1a5490;
                padding-bottom: 10pt;
            }}
            
            h2 {{
                color: #2a5aa0;
                font-size: 18pt;
                margin-top: 20pt;
                margin-bottom: 10pt;
                page-break-after: avoid;
                border-left: 5px solid #2a5aa0;
                padding-left: 10pt;
            }}
            
            h3 {{
                color: #3a6ab0;
                font-size: 14pt;
                margin-top: 15pt;
                margin-bottom: 8pt;
                page-break-after: avoid;
            }}
            
            h4 {{
                color: #4a7ac0;
                font-size: 12pt;
                margin-top: 10pt;
                margin-bottom: 5pt;
                page-break-after: avoid;
            }}
            
            p {{
                margin: 8pt 0;
                text-align: justify;
            }}
            
            ul, ol {{
                margin: 10pt 0;
                padding-left: 30pt;
            }}
            
            li {{
                margin: 5pt 0;
            }}
            
            code {{
                background-color: #f4f4f4;
                padding: 2pt 5pt;
                border-radius: 3pt;
                font-family: 'Courier New', monospace;
                font-size: 10pt;
                color: #d63384;
            }}
            
            pre {{
                background-color: #f4f4f4;
                border-left: 4px solid #2a5aa0;
                padding: 12pt;
                overflow-x: auto;
                font-family: 'Courier New', monospace;
                font-size: 9pt;
                margin: 12pt 0;
                page-break-inside: avoid;
            }}
            
            pre code {{
                background-color: transparent;
                color: #333;
                padding: 0;
            }}
            
            table {{
                border-collapse: collapse;
                width: 100%;
                margin: 15pt 0;
                page-break-inside: avoid;
                font-size: 10pt;
            }}
            
            th {{
                background-color: #2a5aa0;
                color: white;
                padding: 8pt;
                text-align: left;
                font-weight: bold;
                border: 1px solid #1a5490;
            }}
            
            td {{
                padding: 8pt;
                border: 1px solid #ddd;
            }}
            
            tr:nth-child(even) {{
                background-color: #f9f9f9;
            }}
            
            tr:hover {{
                background-color: #f0f5ff;
            }}
            
            em {{
                font-style: italic;
                color: #555;
            }}
            
            strong {{
                font-weight: bold;
                color: #1a5490;
            }}
            
            .highlight {{
                background-color: #fff3cd;
                padding: 2pt 5pt;
                border-radius: 3pt;
            }}
            
            blockquote {{
                border-left: 4px solid #2a5aa0;
                padding-left: 15pt;
                margin-left: 0;
                color: #666;
                font-style: italic;
            }}
            
            a {{
                color: #0066cc;
                text-decoration: none;
            }}
            
            a:hover {{
                text-decoration: underline;
            }}
            
            hr {{
                border: none;
                border-top: 2px solid #2a5aa0;
                margin: 20pt 0;
            }}
            
            .page-break {{
                page-break-after: always;
            }}
        </style>
    </head>
    <body>
        {html_content}
        <hr>
        <footer style="font-size: 9pt; color: #999; text-align: center; margin-top: 30pt;">
            <p>This document provides comprehensive explanation of Row-Level Security requirements for the BRAHMO application.</p>
            <p>For questions or updates, please refer to the project documentation.</p>
        </footer>
    </body>
    </html>
    """
    
    # Convert HTML to PDF
    HTML(string=full_html).write_pdf(output_file)
    print(f"✓ PDF created successfully: {output_file}")
    print(f"  File size: {os.path.getsize(output_file) / 1024:.1f} KB")

if __name__ == "__main__":
    markdown_file = "/home/kodikrishnan/brahmo-rls-isolation/docs/Why_RLS_Needed.md"
    output_file = "/home/kodikrishnan/brahmo-rls-isolation/docs/Why_RLS_Needed.pdf"
    
    if not os.path.exists(markdown_file):
        print(f"Error: {markdown_file} not found")
        exit(1)
    
    print(f"Converting {markdown_file} to PDF...")
    markdown_to_pdf(markdown_file, output_file)
