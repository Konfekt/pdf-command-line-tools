The following command-line tools convert, optimize or search the passed PDF files in batches (speeding it up by [`GNU parallel`](https://www.gnu.org/software/parallel/) whenever available):

- `any2pdf.sh` : convert any type of documents into `PDF`s next to the input using [LibreOffice](https://www.libreoffice.org/download/download/) (also as `pptx2pdf.sh` and `xlsx2pdf.sh`)
- `html2pdf.sh` : convert `HTML` documents into `PDF`s using [`wkhtmltopdf`](https://wkhtmltopdf.org/) (or `htmldoc` if that is missing)
- `md2pdf.sh` : convert `Markdown` documents into `PDF`s using [`pandoc`](https://pandoc.org/);
  arguments before the first file are passed on to `pandoc`;
  the same script is also available as `txt2pdf.sh`, `docx2pdf.sh`, `odt2pdf.sh` and `epub2pdf.sh`, and as `pd2pdf.sh` for all of these input types
- `pdf-merge.sh` : merge multiple `PDF`s into a single `PDF` using `Ghostscript`
- `pdf-deflate.sh` : losslessly shrink `PDF`s using `Ghostscript`
- `pdf-sizeopt.sh` : losslessly shrink `PDF`s using [`pdfsizeopt`](https://github.com/pts/pdfsizeopt)
- `pdf-unpaper.sh` : polish a scanned `PDF` using [`unpaper`](https://github.com/unpaper/unpaper)
- `pdf-ocr.sh` : add a text layer to scanned `PDF`s using [`OCRmyPDF`](https://github.com/ocrmypdf/OCRmyPDF); arguments before the first file are passed on to `ocrmypdf`
- `pdf-crop.sh` : crop the margins of `PDF`s using [`pdfCropMargins`](https://github.com/abarker/pdfCropMargins)
- `pdf-grep.sh` : search for text in `PDF`s (in parallel) using [`pdfgrep`](https://gitlab.com/pdfgrep/pdfgrep)
