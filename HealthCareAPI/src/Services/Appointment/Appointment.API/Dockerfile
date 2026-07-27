FROM mcr.microsoft.com/dotnet/aspnet:10.0-preview AS base
WORKDIR /app
EXPOSE 8080

FROM mcr.microsoft.com/dotnet/sdk:10.0-preview AS build
WORKDIR /src
COPY ["src/SharedKernel/HealthCare.SharedKernel.csproj", "src/SharedKernel/"]
COPY ["src/Services/Appointment/Appointment.Domain/HealthCare.Appointment.Domain.csproj", "src/Services/Appointment/Appointment.Domain/"]
COPY ["src/Services/Appointment/Appointment.Application/HealthCare.Appointment.Application.csproj", "src/Services/Appointment/Appointment.Application/"]
COPY ["src/Services/Appointment/Appointment.Infrastructure/HealthCare.Appointment.Infrastructure.csproj", "src/Services/Appointment/Appointment.Infrastructure/"]
COPY ["src/Services/Appointment/Appointment.API/HealthCare.Appointment.API.csproj", "src/Services/Appointment/Appointment.API/"]
RUN dotnet restore "src/Services/Appointment/Appointment.API/HealthCare.Appointment.API.csproj"
COPY . .
WORKDIR "/src/src/Services/Appointment/Appointment.API"
RUN dotnet build "HealthCare.Appointment.API.csproj" -c Release -o /app/build

FROM build AS publish
RUN dotnet publish "HealthCare.Appointment.API.csproj" -c Release -o /app/publish /p:UseAppHost=false

FROM base AS final
WORKDIR /app
COPY --from=publish /app/publish .
ENTRYPOINT ["dotnet", "HealthCare.Appointment.API.dll"]
