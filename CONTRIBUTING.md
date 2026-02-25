# Contributing to zsh-history-explorer

Thanks for your interest in contributing! This project is open source under the MIT License.

## How to Contribute

### Reporting Issues
- Check existing issues first
- Include your zsh version and OS
- Provide steps to reproduce bugs
- Include relevant history file formats if applicable

### Pull Requests
1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Make your changes
4. Test thoroughly (run `zsh test-plugin.zsh` if available)
5. Commit with clear messages (`git commit -m 'feat: add amazing feature'`)
6. Push to your fork (`git push origin feature/amazing-feature`)
7. Open a Pull Request

### Development Guidelines
- Keep it simple and focused
- Maintain zero external dependencies
- Test on multiple zsh versions if possible
- Follow existing code style
- Update documentation for new features

### Code Style
- Use 2-space indentation
- Use descriptive variable names
- Add comments for complex logic
- Keep functions focused and small

### Testing
Before submitting:
- Test with your own history file
- Verify keybindings don't conflict
- Check encoding edge cases
- Ensure it works with oh-my-zsh, prezto, etc.

### Ideas for Contributions
- Fuzzy matching for command search
- Interactive navigation (arrow keys)
- Additional output formats
- Performance improvements
- Better error messages
- More configuration options
- Integration with other history tools

## License
By contributing, you agree that your contributions will be licensed under the MIT License.

## Questions?
Open an issue for questions or suggestions!
