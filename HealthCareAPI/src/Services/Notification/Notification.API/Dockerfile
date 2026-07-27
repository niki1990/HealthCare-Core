FROM mcr.microsoft.com/dotnet/aspnet:10.0-preview AS base
WORKDIR /app
EXPOSE 8080

FROM mcr.microsoft.com/dotnet/sdk:10.0-preview AS build
WORKDIR /src
COPY ["src/SharedKernel/HealthCare.SharedKernel.csproj", "src/SharedKernel/"]
COPY ["src/Services/Notification/Notification.Domain/HealthCare.Notification.Domain.csproj", "src/Services/Notification/Notification.Domain/"]
COPY ["src/Services/Notification/Notification.Application/HealthCare.Notification.Application.csproj", "src/Services/Notification/Notification.Application/"]
COPY ["src/Services/Notification/Notification.Infrastructure/HealthCare.Notification.Infrastructure.csproj", "src/Services/Notification/Notification.Infrastructure/"]
COPY ["src/Services/Notification/Notification.API/HealthCare.Notification.API.csproj", "src/Services/Notification/Notification.API/"]
RUN dotnet restore "src/Services/Notification/Notification.API/HealthCare.Notification.API.csproj"
COPY . .
WORKDIR "/src/src/Services/Notification/Notification.API"
RUN dotnet build "HealthCare.Notification.API.csproj" -c Release -o /app/build

FROM build AS publish
RUN dotnet publish "HealthCare.Notification.API.csproj" -c Release -o /app/publish /p:UseAppHost=false

FROM base AS final
WORKDIR /app
COPY --from=publish /app/publish .
ENTRYPOINT ["dotnet", "HealthCare.Notification.API.dll"]
