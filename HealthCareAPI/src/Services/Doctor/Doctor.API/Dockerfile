FROM mcr.microsoft.com/dotnet/aspnet:10.0-preview AS base
WORKDIR /app
EXPOSE 8080

FROM mcr.microsoft.com/dotnet/sdk:10.0-preview AS build
WORKDIR /src
COPY ["src/SharedKernel/HealthCare.SharedKernel.csproj", "src/SharedKernel/"]
COPY ["src/Services/Doctor/Doctor.Domain/HealthCare.Doctor.Domain.csproj", "src/Services/Doctor/Doctor.Domain/"]
COPY ["src/Services/Doctor/Doctor.Application/HealthCare.Doctor.Application.csproj", "src/Services/Doctor/Doctor.Application/"]
COPY ["src/Services/Doctor/Doctor.Infrastructure/HealthCare.Doctor.Infrastructure.csproj", "src/Services/Doctor/Doctor.Infrastructure/"]
COPY ["src/Services/Doctor/Doctor.API/HealthCare.Doctor.API.csproj", "src/Services/Doctor/Doctor.API/"]
RUN dotnet restore "src/Services/Doctor/Doctor.API/HealthCare.Doctor.API.csproj"
COPY . .
WORKDIR "/src/src/Services/Doctor/Doctor.API"
RUN dotnet build "HealthCare.Doctor.API.csproj" -c Release -o /app/build

FROM build AS publish
RUN dotnet publish "HealthCare.Doctor.API.csproj" -c Release -o /app/publish /p:UseAppHost=false

FROM base AS final
WORKDIR /app
COPY --from=publish /app/publish .
ENTRYPOINT ["dotnet", "HealthCare.Doctor.API.dll"]
