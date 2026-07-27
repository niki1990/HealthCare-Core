FROM mcr.microsoft.com/dotnet/aspnet:10.0-preview AS base
WORKDIR /app
EXPOSE 8080

FROM mcr.microsoft.com/dotnet/sdk:10.0-preview AS build
WORKDIR /src
COPY ["src/SharedKernel/HealthCare.SharedKernel.csproj", "src/SharedKernel/"]
COPY ["src/Services/Auth/Auth.Domain/HealthCare.Auth.Domain.csproj", "src/Services/Auth/Auth.Domain/"]
COPY ["src/Services/Auth/Auth.Application/HealthCare.Auth.Application.csproj", "src/Services/Auth/Auth.Application/"]
COPY ["src/Services/Auth/Auth.Infrastructure/HealthCare.Auth.Infrastructure.csproj", "src/Services/Auth/Auth.Infrastructure/"]
COPY ["src/Services/Auth/Auth.API/HealthCare.Auth.API.csproj", "src/Services/Auth/Auth.API/"]
RUN dotnet restore "src/Services/Auth/Auth.API/HealthCare.Auth.API.csproj"
COPY . .
WORKDIR "/src/src/Services/Auth/Auth.API"
RUN dotnet build "HealthCare.Auth.API.csproj" -c Release -o /app/build

FROM build AS publish
RUN dotnet publish "HealthCare.Auth.API.csproj" -c Release -o /app/publish /p:UseAppHost=false

FROM base AS final
WORKDIR /app
COPY --from=publish /app/publish .
ENTRYPOINT ["dotnet", "HealthCare.Auth.API.dll"]
