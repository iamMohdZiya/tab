const puppeteer = require('puppeteer');
const fs = require('fs');
const path = require('path');

(async () => {
  try {
    console.log('Starting PDF generation...');

    // Get prefix data from JSON file (passed as command line argument)
    let prefixData = [];
    if (process.argv[2]) {
      try {
        const dataPath = process.argv[2];
        console.log('Reading prefix data from: ' + dataPath);
        const jsonContent = fs.readFileSync(dataPath, 'utf8');
        prefixData = JSON.parse(jsonContent);
        console.log('Received ' + prefixData.length + ' prefix records');
      } catch (e) {
        console.log('Could not read/parse prefix data: ' + e.message);
        prefixData = [];
      }
    } else {
      console.log('No data file path provided, using empty array');
    }

    // 1. Launch a headless browser
    const browser = await puppeteer.launch({
      headless: 'new',
      args: ['--no-sandbox', '--disable-setuid-sandbox']
    });
    const page = await browser.newPage();

    // Generate table rows from prefix data
    let tableRows = '';
    if (prefixData && prefixData.length > 0) {
      prefixData.forEach((prefix, index) => {
        tableRows += `
          <tr>
            <td>${index + 1}</td>
            <td>${prefix.prefixName || '-'}</td>
            <td>${prefix.gender || '-'}</td>
            <td>${prefix.prefixOf || '-'}</td>
          </tr>
        `;
      });
    } else {
      tableRows = '<tr><td colspan="4">No prefix data available</td></tr>';
    }

    // 2. Set the HTML content with prefix master table - Simple styling
    const htmlContent = `
      <!DOCTYPE html>
      <html>
      <head>
        <meta charset="UTF-8">
        <style>
          body {
            font-family: Arial, sans-serif;
            margin: 20px;
            color: #333;
          }
          h1 {
            text-align: center;
            color: #333;
            border-bottom: 2px solid #333;
            padding-bottom: 10px;
          }
          table {
            width: 100%;
            border-collapse: collapse;
            margin: 20px 0;
          }
          thead {
            background-color: #e0e0e0;
          }
          th {
            border: 1px solid #999;
            padding: 10px;
            text-align: left;
            font-weight: bold;
          }
          td {
            border: 1px solid #999;
            padding: 8px;
          }
          tbody tr:nth-child(even) {
            background-color: #f9f9f9;
          }
          .footer {
            text-align: center;
            margin-top: 30px;
            font-size: 12px;
            color: #666;
          }
        </style>
      </head>
      <body>
        <h1>Prefix Master Data Report</h1>

        <table>
          <thead>
            <tr>
              <th>S.No</th>
              <th>Prefix Name</th>
              <th>Gender</th>
              <th>Prefix Of</th>
            </tr>
          </thead>
          <tbody>
            ${tableRows}
          </tbody>
        </table>

        <div class="footer">
          <p>Generated on: ${new Date().toLocaleString()}</p>
        </div>
      </body>
      </html>
    `;

    await page.setContent(htmlContent, { waitUntil: 'networkidle0' });

    // 3. Generate the PDF with background graphics
    await page.pdf({
      path: 'prefix-master.pdf',
      format: 'A4',
      printBackground: true,
      margin: {
        top: '20px',
        right: '20px',
        bottom: '20px',
        left: '20px'
      }
    });

    console.log('PDF generated successfully: prefix-master.pdf');
    await browser.close();
    process.exit(0);

  } catch (error) {
    console.error('Error generating PDF:', error);
    process.exit(1);
  }
})();