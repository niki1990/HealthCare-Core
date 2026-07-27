namespace HealthCare.SharedKernel.Infrastructure;

/// <summary>
/// Provides an abstraction for sending emails, supporting both plain text and template-based emails.
/// </summary>
public interface IEmailService
{
    /// <summary>
    /// Sends an email to the specified recipient.
    /// </summary>
    /// <param name="to">The recipient email address.</param>
    /// <param name="subject">The email subject line.</param>
    /// <param name="body">The email body content.</param>
    /// <param name="isHtml">Whether the body content is HTML formatted.</param>
    /// <param name="cancellationToken">A token to cancel the operation.</param>
    Task SendEmailAsync(string to, string subject, string body, bool isHtml = false, CancellationToken cancellationToken = default);

    /// <summary>
    /// Sends a template-based email to the specified recipient.
    /// </summary>
    /// <param name="to">The recipient email address.</param>
    /// <param name="templateName">The name of the email template to use.</param>
    /// <param name="templateData">A dictionary of key-value pairs to populate the template placeholders.</param>
    /// <param name="cancellationToken">A token to cancel the operation.</param>
    Task SendTemplateEmailAsync(string to, string templateName, IDictionary<string, string> templateData, CancellationToken cancellationToken = default);
}
