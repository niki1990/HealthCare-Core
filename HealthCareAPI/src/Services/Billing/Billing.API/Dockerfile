FROM mcr.microsoft.com/dotnet/aspnet:10.0-preview AS base
WORKDIR /app
EXPOSE 8080

FROM mcr.microsoft.com/dotnet/sdk:10.0-preview AS build
WORKDIR /src
COPY ["src/SharedKernel/HealthCare.SharedKernel.csproj", "src/SharedKernel/"]
COPY ["src/Services/Billing/Billing.Domain/HealthCare.Billing.Domain.csproj", "src/Services/Billing/Billing.Domain/"]
COPY ["src/Services/Billing/Billing.Application/HealthCare.Billing.Application.csproj", "src/Services/Billing/Billing.Application/"]
COPY ["src/Services/Billing/Billing.Infrastructure/HealthCare.Billing.Infrastructure.csproj", "src/Services/Billing/Billing.Infrastructure/"]
COPY ["src/Services/Billing/Billing.API/HealthCare.Billing.API.csproj", "src/Services/Billing/Billing.API/"]
RUN dotnet restore "src/Services/Billing/Billing.API/HealthCare.Billing.API.csproj"
COPY . .
WORKDIR "/src/src/Services/Billing/Billing.API"
RUN dotnet build "HealthCare.Billing.API.csproj" -c Release -o /app/build

FROM build AS publish
RUN dotnet publish "HealthCare.Billing.API.csproj" -c Release -o /app/publish /p:UseAppHost=false

FROM base AS final
WORKDIR /app
COPY --from=publish /app/publish .
ENTRYPOINT ["dotnet", "HealthCare.Billing.API.dll"]
