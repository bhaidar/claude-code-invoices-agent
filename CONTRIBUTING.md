# Contributing to Invoice Processing Plugin

Thank you for your interest in contributing! This plugin is designed to be easily customizable for different invoice formats.

## Ways to Contribute

### 1. Share Your Invoice Format

If you've successfully adapted this plugin for a different invoice format:
- Create an example in `examples/formats/your-format/`
- Include sample agent configuration
- Document the extraction patterns used
- Submit as PR

### 2. Performance Improvements

- Optimize PDF parsing logic
- Improve parallel processing efficiency
- Reduce memory footprint
- Better error handling

### 3. New Features

Ideas welcome:
- Support for additional output formats (Excel, JSON, SQL)
- OCR support for scanned invoices
- Invoice validation rules
- Duplicate detection
- Multi-currency support

### 4. Documentation

- Add more customization examples
- Improve troubleshooting guide
- Create video tutorials
- Translate to other languages

## Development Workflow

1. **Fork the repository**
   ```bash
   gh repo fork [owner]/claude-code-invoices-agent
   ```

2. **Create feature branch**
   ```bash
   git checkout -b bill/your-feature-name
   ```

3. **Test with sample invoices**
   - Use 1-2 PDFs first
   - Verify CSV output quality
   - Test with edge cases

4. **Document your changes**
   - Update README if needed
   - Add inline comments for complex logic
   - Include examples

5. **Submit pull request**
   ```bash
   git push origin bill/your-feature-name
   gh pr create
   ```

## Code Style

- Keep agent prompts clear and concise
- Use descriptive variable names in scripts
- Comment complex regex patterns
- Follow existing file structure

## Testing Guidelines

Before submitting PR:
- [ ] Test with at least 3 different invoice samples
- [ ] Verify CSV output has correct headers
- [ ] Check merge script works correctly
- [ ] Ensure no errors in logs/errors.log
- [ ] Test with both small (1-10 PDFs) and larger batches

## Reporting Issues

When reporting bugs, include:
1. Invoice format description (or sample with sensitive data removed)
2. Error messages from logs/errors.log
3. Expected vs. actual CSV output
4. Claude Code version
5. Operating system

## Questions?

Open a discussion or issue. We're here to help!
